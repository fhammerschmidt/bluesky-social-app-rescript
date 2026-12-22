type skipReason = [#gif | #"below-byte-threshold" | #"no-webcodecs" | #"compress-error-fallback"]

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

type asset = {
  mimeType: Nullable.t<string>,
  fileSize: Nullable.t<float>,
  duration: Nullable.t<float>,
  width: Nullable.t<float>,
  height: Nullable.t<float>,
}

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

type options = {asset: asset, signal: Bindings.Abort.signal, metric: 'a. (event, 'a) => unit}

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
