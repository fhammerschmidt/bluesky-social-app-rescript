type skipReason = VideoMetricPayloads.skipReason

type errorValue = JsPromise.reason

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

let createVideoTelemetry: options => telemetry
