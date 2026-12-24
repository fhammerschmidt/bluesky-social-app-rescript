module Client = RescriptAtproto.Client
module Types = ComposerVideoTypes

type status = RescriptAtproto.VideoJob.status
type compressedVideo = Types.compressedVideo
type reply = {jobStatus: status}
type params = {jobId: string}

@module("#/lexicons") @scope(("app", "bsky", "video"))
external getJobStatus: Client.method<params, reply> = "getJobStatus"

@get external jobId: status => string = "jobId"
@get external state: status => string = "state"
@get external blob: status => Nullable.t<RescriptAtproto.BlobRef.t> = "blob"
@get external failureCode: status => Nullable.t<string> = "failureCode"
@get external error: status => Nullable.t<string> = "error"
@get external skipReason: compressedVideo => VideoTelemetry.skipReason = "passthroughReason"

type compressOptions = {
  onProgress: float => unit,
  signal: Bindings.Abort.signal,
  onProbe: VideoTelemetry.metadata => unit,
}

@module("#/lib/media/video/compress")
external compressVideo: (Types.asset, compressOptions) => promise<compressedVideo> = "compressVideo"

type logger
type details = {safeMessage: Bindings.JsPromise.reason}
@module("#/logger") external logger: logger = "logger"
@send external logError: (logger, string, details) => unit = "error"

type pollPlan = {
  aborted: unit => bool,
  poll: unit => unit => promise<reply>,
  readStatus: reply => status,
  statusRead: unit => unit,
  inspect: status => Nullable.t<RescriptAtproto.BlobRef.t>,
  failed: (Nullable.t<status>, Bindings.JsPromise.reason) => option<promise<unit>>,
  update: (status, Nullable.t<RescriptAtproto.BlobRef.t>) => unit,
  more: status => bool,
  wait: unit => promise<unit>,
}

type plan = {
  compress: unit => promise<compressedVideo>,
  compressFailed: Bindings.JsPromise.reason => unit,
  compressed: compressedVideo => unit,
  upload: compressedVideo => promise<status>,
  uploadFailed: Bindings.JsPromise.reason => unit,
  processing: status => pollPlan,
}

type processor<'result> = (
  Types.asset,
  Types.action => unit,
  Client.t,
  Bindings.Url.input,
  Bindings.Abort.signal,
  Bindings.Lingui.i18n,
  VideoTelemetry.telemetry,
) => 'result

@module("./videoProcessNative")
external createProcessor: processor<plan> => processor<promise<unit>> = "createVideoProcessor"

@module("#/lib/media/video/errors") @instanceOf("VideoTooLargeError")
type videoTooLargeError = private JsError.t

@unboxed
type compressReason =
  | Abort(MultipartApiTypes.abortError)
  | TooLarge(videoTooLargeError)
  | Other(dict<unknown>)
  | Text(string)
  | Number(float)
  | Bool(bool)
  | Big(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

@unboxed
type uploadReason =
  | Abort(MultipartApiTypes.abortError)
  | Multipart(MultipartApiTypes.multipartError)
  | Limit(VideoUploadShared.uploadLimitError)
  | Other(dict<unknown>)
  | Text(string)
  | Number(float)
  | Bool(bool)
  | Big(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

// Raw native rejections are reclassified by the imported native classes.
external classifyCompress: Bindings.JsPromise.reason => compressReason = "%identity"
external classifyUpload: Bindings.JsPromise.reason => uploadReason = "%identity"
@get external errorMessage: Bindings.JsPromise.reason => string = "message"
