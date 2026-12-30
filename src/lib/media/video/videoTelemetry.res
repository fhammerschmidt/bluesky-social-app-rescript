type outcome = [#ok | #error | #cancelled]
type skipReason = VideoMetricPayloads.skipReason

// Catch values can be any JavaScript shape. Known Error instances get native
// instanceof discrimination without representing foreign values as ReScript exn.
type errorValue = JsPromise.reason

@val external toString: 'a => string = "String"

let errorClass = e =>
  switch e {
  | JsPromise.Error(e) =>
    let name = JsError.name(e)
    JsValue.isTruthy(name) ? name : "Error"
  | _ => "Unknown"
  }

let errorMessage = e =>
  switch e {
  | JsPromise.Error(e) => JsError.message(e)
  | _ => toString(e)
  }->String.slice(~start=0, ~end=256)

type asset = ExpoImagePicker.asset

type metadata = {
  mimeType: string,
  codec: string,
  width: float,
  height: float,
  duration: float,
  bitrate: float,
  fileSize: float,
  hasAudio: bool,
  frameRate: float,
  rotation: float,
  isHDR: bool,
}

type skipped = {size: float, mimeType: string, skipReason: skipReason}
type completed = {size: float, mimeType: string}

type options = {asset: asset, signal: Abort.signal, metric: 'a. (MetricEvent.event<'a>, 'a) => unit}

type telemetry = {
  uploadId: string,
  engine: string,
  picked: unit => unit,
  compressStarted: unit => unit,
  probed: metadata => unit,
  compressSkipped: skipped => unit,
  compressCompleted: completed => unit,
  compressFailed: errorValue => unit,
  uploadStarted: float => unit,
  uploadCompleted: string => unit,
  uploadFailed: errorValue => unit,
  processingStarted: string => unit,
  processingCompleted: unit => unit,
  processingFailed: errorValue => unit,
  published: unit => unit,
}

// Keep the app's native/web Sentry wrapper so the real resolver still selects
// the existing curated platform SDK. Parent span is inactive.
type parentAttributes = {
  uploadId: string,
  engine: string,
  @as("video.source.mime") sourceMime: string,
  @as("video.source.bytes") bytes: float,
  @as("video.source.durationMs") duration: float,
  @as("video.source.width") width: float,
  @as("video.source.height") height: float,
}

type childAttributes = {uploadId: string, engine: string}

let compressEngine =
  NativeApi.Platform.os === #web
    ? "web:mediabunny@1.66.5"
    : "native:@bsky.app/video-compressor@0.3.3"

let createVideoTelemetry = (options: options): telemetry => {
  let asset = options.asset
  let signal = options.signal
  let metric = options.metric
  let uploadId = Nanoid.nonSecure()
  let engine = compressEngine
  let startedAt = Date.now()
  let phase = ref(None)
  let phaseStartedAt = ref(startedAt)
  let jobId = ref(None)
  let uploadBytes = ref(Nullable.undefined)
  let txnEnded = ref(false)
  let abortBound = ref(true)
  let txn = SentrySpan.inactive({
    name: "video.upload",
    op: "video.upload",
    attributes: (
      {
        uploadId,
        engine,
        sourceMime: asset->ExpoImagePicker.mimeType->Nullable.getOr("unknown"),
        bytes: asset->ExpoImagePicker.fileSize->Nullable.getOr(0.0),
        duration: asset->ExpoImagePicker.duration->Nullable.getOr(0.0),
        width: asset->ExpoImagePicker.nullableWidth->Nullable.getOr(0.0),
        height: asset->ExpoImagePicker.nullableHeight->Nullable.getOr(0.0),
      }: parentAttributes
    ),
  })
  let phaseSpan = ref(Nullable.undefined)
  let endPhaseSpan = () => {
    if JsValue.isTruthy(phaseSpan.contents) {
      switch phaseSpan.contents {
      | Nullable.Value(span) =>
        span->SentryScope.endSpan
        phaseSpan := Nullable.undefined
      | _ => ()
      }
    }
  }
  let enterPhase = (next, spanName) => {
    endPhaseSpan()
    phase := Some(next)
    phaseStartedAt := Date.now()
    phaseSpan := Nullable.make(
      SentryRuntime.\"Sentry".withActiveSpan(txn, () =>
        SentrySpan.inactive({
          name: spanName,
          op: spanName,
          attributes: ({uploadId, engine}: childAttributes),
        })
      ),
    )
  }
  let endTxn = (outcome: outcome) => {
    if !txnEnded.contents {
      txnEnded := true
      endPhaseSpan()
      txn->SentryScope.setSpanAttribute("outcome", outcome)
      txn->SentryScope.endSpan
    }
  }
  let onAbort = () => {
    switch phase.contents {
    | Some(phase) =>
      metric(
        MetricEvent.videoUploadAbandoned,
        (
          {
            uploadId,
            engine,
            phase,
            jobId: jobId.contents,
            elapsedInPhaseMs: Date.now() -. phaseStartedAt.contents,
          }: VideoMetricPayloads.videoUploadAbandoned
        ),
      )
    | None => ()
    }
    endTxn(#cancelled)
    abortBound := false
  }
  let detachAbort = () => {
    if abortBound.contents {
      abortBound := false
      signal->Abort.removeEventListener("abort", onAbort)
    }
  }
  signal->Abort.addEventListener("abort", onAbort, {once: true})
  {
    uploadId,
    engine,
    picked: () => {
      let _ = metric(
        MetricEvent.videoUploadPicked,
        (
          {
            uploadId,
            engine,
            sourceMimeType: asset->ExpoImagePicker.mimeType,
            sourceBytes: asset->ExpoImagePicker.fileSize,
            sourceDurationMs: asset->ExpoImagePicker.duration->Nullable.toOption,
            sourceWidth: asset->ExpoImagePicker.nullableWidth,
            sourceHeight: asset->ExpoImagePicker.nullableHeight,
          }: VideoMetricPayloads.videoUploadPicked
        ),
      )
    },
    compressStarted: () => {
      enterPhase(#compress, "video.compress")
      metric(
        MetricEvent.videoUploadCompressStarted,
        (
          {
            uploadId,
            engine,
            sourceBytes: asset->ExpoImagePicker.fileSize,
          }: VideoMetricPayloads.videoUploadCompressStarted
        ),
      )
    },
    probed: metadata => {
      let _ = metric(
        MetricEvent.videoUploadProbed,
        (
          {
            uploadId,
            engine,
            mimeType: metadata.mimeType,
            codec: metadata.codec,
            width: metadata.width,
            height: metadata.height,
            duration: metadata.duration,
            bitrate: metadata.bitrate,
            fileSize: metadata.fileSize,
            hasAudio: metadata.hasAudio,
            frameRate: metadata.frameRate,
            rotation: metadata.rotation,
            isHDR: metadata.isHDR,
          }: VideoMetricPayloads.videoUploadProbed
        ),
      )
    },
    compressSkipped: video => {
      metric(
        MetricEvent.videoUploadCompressSkipped,
        (
          {
            uploadId,
            engine,
            skipReason: video.skipReason,
            bytes: video.size,
            mimeType: video.mimeType,
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: VideoMetricPayloads.videoUploadCompressSkipped
        ),
      )
      endPhaseSpan()
      phase := None
    },
    compressCompleted: video => {
      metric(
        MetricEvent.videoUploadCompressCompleted,
        (
          {
            uploadId,
            engine,
            bytesIn: asset->ExpoImagePicker.fileSize,
            bytesOut: video.size,
            outputMimeType: video.mimeType,
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: VideoMetricPayloads.videoUploadCompressCompleted
        ),
      )
      endPhaseSpan()
      phase := None
    },
    compressFailed: e => {
      metric(
        MetricEvent.videoUploadCompressFailed,
        (
          {
            uploadId,
            engine,
            errorClass: errorClass(e),
            errorMessage: errorMessage(e),
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: VideoMetricPayloads.videoUploadCompressFailed
        ),
      )
      endTxn(#error)
      detachAbort()
    },
    uploadStarted: bytes => {
      uploadBytes := Nullable.make(bytes)
      enterPhase(#upload, "video.upload.transfer")
      metric(
        MetricEvent.videoUploadUploadStarted,
        ({uploadId, engine, bytes}: VideoMetricPayloads.videoUploadUploadStarted),
      )
    },
    uploadCompleted: id => {
      jobId := Some(id)
      let elapsedMs = Date.now() -. phaseStartedAt.contents
      let bytes = uploadBytes.contents->Nullable.getOr(0.0)
      metric(
        MetricEvent.videoUploadUploadCompleted,
        (
          {
            uploadId,
            engine,
            jobId: id,
            bytes,
            elapsedMs,
            throughputBytesPerSec: elapsedMs > 0.0 ? Math.round(bytes *. 1000.0 /. elapsedMs) : 0.0,
          }: VideoMetricPayloads.videoUploadUploadCompleted
        ),
      )
      endPhaseSpan()
      phase := None
    },
    uploadFailed: e => {
      metric(
        MetricEvent.videoUploadUploadFailed,
        (
          {
            uploadId,
            engine,
            bytes: uploadBytes.contents->Nullable.getOr(0.0),
            errorClass: errorClass(e),
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: VideoMetricPayloads.videoUploadUploadFailed
        ),
      )
      endTxn(#error)
      detachAbort()
    },
    processingStarted: id => {
      jobId := Some(id)
      enterPhase(#processing, "video.processing")
      metric(
        MetricEvent.videoUploadProcessingStarted,
        ({uploadId, engine, jobId: id}: VideoMetricPayloads.videoUploadProcessingStarted),
      )
    },
    processingCompleted: () => {
      metric(
        MetricEvent.videoUploadProcessingCompleted,
        (
          {
            uploadId,
            engine,
            jobId: jobId.contents->Option.getOr(""),
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: VideoMetricPayloads.videoUploadProcessingCompleted
        ),
      )
      // Upload pipeline finished; publishing is a separate user action.
      endTxn(#ok)
      detachAbort()
    },
    processingFailed: e => {
      metric(
        MetricEvent.videoUploadProcessingFailed,
        (
          {
            uploadId,
            engine,
            jobId: jobId.contents->Option.getOr(""),
            errorClass: errorClass(e),
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: VideoMetricPayloads.videoUploadProcessingFailed
        ),
      )
      endTxn(#error)
      detachAbort()
    },
    published: () =>
      metric(
        MetricEvent.videoUploadPublished,
        (
          {
            uploadId,
            engine,
            jobId: jobId.contents->Option.getOr(""),
            totalElapsedMs: Date.now() -. startedAt,
          }: VideoMetricPayloads.videoUploadPublished
        ),
      ),
  }
}
