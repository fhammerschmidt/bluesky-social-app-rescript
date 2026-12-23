module Abort = Bindings.Abort
module JsValue = Bindings.JsValue

type phase = [#compress | #upload | #processing]
type outcome = [#ok | #error | #cancelled]
type skipReason = [#gif | #"below-byte-threshold" | #"no-webcodecs" | #"compress-error-fallback"]

// Catch values can be any JavaScript shape. Known Error instances get native
// instanceof discrimination without representing foreign values as ReScript exn.
@unboxed
type errorValue =
  | Error(JsError.t)
  | Obj(dict<unknown>)
  | Text(string)
  | Num(float)
  | Bool(bool)
  | Big(bigint)
  | Sym(Symbol.t)
  | Fn(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

@val external toString: 'a => string = "String"

let errorClass = e =>
  switch e {
  | Error(e) =>
    let name = JsError.name(e)
    JsValue.isTruthy(name) ? name : "Error"
  | _ => "Unknown"
  }

let errorMessage = e =>
  switch e {
  | Error(e) => JsError.message(e)
  | _ => toString(e)
  }->String.slice(~start=0, ~end=256)

type asset = Bindings.ExpoImagePicker.asset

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

type event = [
  | #"video:upload:picked"
  | #"video:upload:compressStarted"
  | #"video:upload:probed"
  | #"video:upload:compressSkipped"
  | #"video:upload:compressCompleted"
  | #"video:upload:compressFailed"
  | #"video:upload:uploadStarted"
  | #"video:upload:uploadCompleted"
  | #"video:upload:uploadFailed"
  | #"video:upload:processingStarted"
  | #"video:upload:processingCompleted"
  | #"video:upload:processingFailed"
  | #"video:upload:published"
  | #"video:upload:abandoned"
]

// The polymorphic callback supports the existing metric argument pairs
// without casting each typed payload to unknown.
type options = {asset: asset, signal: Abort.signal, metric: 'a. (event, 'a) => unit}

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

type pickedPayload = {
  uploadId: string,
  engine: string,
  sourceMimeType: Nullable.t<string>,
  sourceBytes: Nullable.t<float>,
  sourceDurationMs: option<float>,
  sourceWidth: Nullable.t<float>,
  sourceHeight: Nullable.t<float>,
}

type compressStartedPayload = {uploadId: string, engine: string, sourceBytes: Nullable.t<float>}

type probedPayload = {
  uploadId: string,
  engine: string,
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

type skippedPayload = {
  uploadId: string,
  engine: string,
  skipReason: skipReason,
  bytes: float,
  mimeType: string,
  elapsedMs: float,
}

type completedPayload = {
  uploadId: string,
  engine: string,
  bytesIn: Nullable.t<float>,
  bytesOut: float,
  outputMimeType: string,
  elapsedMs: float,
}

type compressFailedPayload = {
  uploadId: string,
  engine: string,
  errorClass: string,
  errorMessage: string,
  elapsedMs: float,
}

type uploadStartedPayload = {uploadId: string, engine: string, bytes: float}

type uploadCompletedPayload = {
  uploadId: string,
  engine: string,
  jobId: string,
  bytes: float,
  elapsedMs: float,
  throughputBytesPerSec: float,
}

type uploadFailedPayload = {
  uploadId: string,
  engine: string,
  bytes: float,
  errorClass: string,
  elapsedMs: float,
}

type processingStartedPayload = {uploadId: string, engine: string, jobId: string}

type processingCompletedPayload = {
  uploadId: string,
  engine: string,
  jobId: string,
  elapsedMs: float,
}

type processingFailedPayload = {
  uploadId: string,
  engine: string,
  jobId: string,
  errorClass: string,
  elapsedMs: float,
}

type publishedPayload = {uploadId: string, engine: string, jobId: string, totalElapsedMs: float}

type abandonedPayload = {
  uploadId: string,
  engine: string,
  phase: phase,
  jobId: Nullable.t<string>,
  elapsedInPhaseMs: float,
}

// Keep the app's native/web Sentry wrapper so the real resolver still selects
// the existing curated platform SDK. Parent span is inactive.
type span
type spanOptions<'a> = {name: string, op: string, attributes: 'a}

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

@module("#/logger/sentry/lib") @scope("Sentry")
external inactiveSpan: spanOptions<'a> => span = "startInactiveSpan"

@module("#/logger/sentry/lib") @scope("Sentry")
external withActiveSpan: (span, unit => span) => span = "withActiveSpan"

@send external endSpan: span => unit = "end"
@send external setOutcome: (span, string, outcome) => unit = "setAttribute"

let compressEngine =
  Bindings.NativeApi.Platform.os === "web"
    ? "web:mediabunny@1.66.5"
    : "native:@bsky.app/video-compressor@0.3.3"

let createVideoTelemetry = (options: options): telemetry => {
  let asset = options.asset
  let signal = options.signal
  let metric = options.metric
  let uploadId = Bindings.Nanoid.nonSecure()
  let engine = compressEngine
  let startedAt = Date.now()
  let phase = ref(None)
  let phaseStartedAt = ref(startedAt)
  let jobId = ref(Nullable.undefined)
  let uploadBytes = ref(Nullable.undefined)
  let txnEnded = ref(false)
  let abortBound = ref(true)
  let txn = inactiveSpan({
    name: "video.upload",
    op: "video.upload",
    attributes: (
      {
        uploadId,
        engine,
        sourceMime: asset->Bindings.ExpoImagePicker.mimeType->Nullable.getOr("unknown"),
        bytes: asset->Bindings.ExpoImagePicker.fileSize->Nullable.getOr(0.0),
        duration: asset->Bindings.ExpoImagePicker.duration->Nullable.getOr(0.0),
        width: asset->Bindings.ExpoImagePicker.nullableWidth->Nullable.getOr(0.0),
        height: asset->Bindings.ExpoImagePicker.nullableHeight->Nullable.getOr(0.0),
      }: parentAttributes
    ),
  })
  let phaseSpan = ref(Nullable.undefined)
  let endPhaseSpan = () => {
    if JsValue.isTruthy(phaseSpan.contents) {
      switch phaseSpan.contents {
      | Nullable.Value(span) =>
        span->endSpan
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
      withActiveSpan(txn, () =>
        inactiveSpan({
          name: spanName,
          op: spanName,
          attributes: ({uploadId, engine}: childAttributes),
        })
      ),
    )
  }
  let endTxn = outcome => {
    if !txnEnded.contents {
      txnEnded := true
      endPhaseSpan()
      txn->setOutcome("outcome", outcome)
      txn->endSpan
    }
  }
  let onAbort = () => {
    switch phase.contents {
    | Some(phase) =>
      metric(
        #"video:upload:abandoned",
        (
          {
            uploadId,
            engine,
            phase,
            jobId: jobId.contents,
            elapsedInPhaseMs: Date.now() -. phaseStartedAt.contents,
          }: abandonedPayload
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
        #"video:upload:picked",
        (
          {
            uploadId,
            engine,
            sourceMimeType: asset->Bindings.ExpoImagePicker.mimeType,
            sourceBytes: asset->Bindings.ExpoImagePicker.fileSize,
            sourceDurationMs: asset->Bindings.ExpoImagePicker.duration->Nullable.toOption,
            sourceWidth: asset->Bindings.ExpoImagePicker.nullableWidth,
            sourceHeight: asset->Bindings.ExpoImagePicker.nullableHeight,
          }: pickedPayload
        ),
      )
    },
    compressStarted: () => {
      enterPhase(#compress, "video.compress")
      metric(
        #"video:upload:compressStarted",
        (
          {
            uploadId,
            engine,
            sourceBytes: asset->Bindings.ExpoImagePicker.fileSize,
          }: compressStartedPayload
        ),
      )
    },
    probed: metadata => {
      let _ = metric(
        #"video:upload:probed",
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
          }: probedPayload
        ),
      )
    },
    compressSkipped: video => {
      metric(
        #"video:upload:compressSkipped",
        (
          {
            uploadId,
            engine,
            skipReason: video.skipReason,
            bytes: video.size,
            mimeType: video.mimeType,
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: skippedPayload
        ),
      )
      endPhaseSpan()
      phase := None
    },
    compressCompleted: video => {
      metric(
        #"video:upload:compressCompleted",
        (
          {
            uploadId,
            engine,
            bytesIn: asset->Bindings.ExpoImagePicker.fileSize,
            bytesOut: video.size,
            outputMimeType: video.mimeType,
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: completedPayload
        ),
      )
      endPhaseSpan()
      phase := None
    },
    compressFailed: e => {
      metric(
        #"video:upload:compressFailed",
        (
          {
            uploadId,
            engine,
            errorClass: errorClass(e),
            errorMessage: errorMessage(e),
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: compressFailedPayload
        ),
      )
      endTxn(#error)
      detachAbort()
    },
    uploadStarted: bytes => {
      uploadBytes := Nullable.make(bytes)
      enterPhase(#upload, "video.upload.transfer")
      metric(#"video:upload:uploadStarted", ({uploadId, engine, bytes}: uploadStartedPayload))
    },
    uploadCompleted: id => {
      jobId := Nullable.make(id)
      let elapsedMs = Date.now() -. phaseStartedAt.contents
      let bytes = uploadBytes.contents->Nullable.getOr(0.0)
      metric(
        #"video:upload:uploadCompleted",
        (
          {
            uploadId,
            engine,
            jobId: id,
            bytes,
            elapsedMs,
            throughputBytesPerSec: elapsedMs > 0.0 ? Math.round(bytes *. 1000.0 /. elapsedMs) : 0.0,
          }: uploadCompletedPayload
        ),
      )
      endPhaseSpan()
      phase := None
    },
    uploadFailed: e => {
      metric(
        #"video:upload:uploadFailed",
        (
          {
            uploadId,
            engine,
            bytes: uploadBytes.contents->Nullable.getOr(0.0),
            errorClass: errorClass(e),
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: uploadFailedPayload
        ),
      )
      endTxn(#error)
      detachAbort()
    },
    processingStarted: id => {
      jobId := Nullable.make(id)
      enterPhase(#processing, "video.processing")
      metric(
        #"video:upload:processingStarted",
        ({uploadId, engine, jobId: id}: processingStartedPayload),
      )
    },
    processingCompleted: () => {
      metric(
        #"video:upload:processingCompleted",
        (
          {
            uploadId,
            engine,
            jobId: jobId.contents->Nullable.getOr(""),
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: processingCompletedPayload
        ),
      )
      // Upload pipeline finished; publishing is a separate user action.
      endTxn(#ok)
      detachAbort()
    },
    processingFailed: e => {
      metric(
        #"video:upload:processingFailed",
        (
          {
            uploadId,
            engine,
            jobId: jobId.contents->Nullable.getOr(""),
            errorClass: errorClass(e),
            elapsedMs: Date.now() -. phaseStartedAt.contents,
          }: processingFailedPayload
        ),
      )
      endTxn(#error)
      detachAbort()
    },
    published: () =>
      metric(
        #"video:upload:published",
        (
          {
            uploadId,
            engine,
            jobId: jobId.contents->Nullable.getOr(""),
            totalElapsedMs: Date.now() -. startedAt,
          }: publishedPayload
        ),
      ),
  }
}
