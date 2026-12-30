module Abort = Bindings.Abort
@module("#/lib/async/cancelable") @instanceOf("AbortError") type abortError = private JsError.t
@module("#/lib/async/cancelable") @new external abortError: unit => abortError = "AbortError"

@module("./multipartRequestNative") @instanceOf("MultipartUploadError")
type multipartError = private JsError.t

@module("./multipartRequestNative") @new
external multipartError: (string, Nullable.t<string>, float) => multipartError =
  "MultipartUploadError"

type errorClass

@module("./multipartRequestNative")
external multipartErrorClass: errorClass = "MultipartUploadError"

@get external errorCode: multipartError => option<string> = "error"
@get external errorStatus: multipartError => option<float> = "status"
@get external errorStatusValue: multipartError => float = "status"

type requestOptions = {
  route: string,
  token: string,
  signal: Nullable.t<Abort.signal>,
  method: option<[#GET | #POST]>,
  body: option<dict<unknown>>,
  params: option<dict<string>>,
}

type never

type requestPlan = {
  fetch: unit => promise<Fetch.response>,
  onFetchError: JsPromise.reason => never,
  finish: (Fetch.response, string) => Nullable.t<unknown>,
}

@module("./multipartRequestNative")
external createRequest: (requestOptions => requestPlan) => requestOptions => promise<
  Nullable.t<unknown>,
> = "createMultipartRequest"

@get external message: unknown => Nullable.t<string> = "message"
@get external code: unknown => Nullable.t<string> = "error"

type video = {size: float, mimeType: string}
type start = {token: string, video: video, name: string, signal: Abort.signal}

type status = Nullable.t<unknown>

// The service contract has six known values. Preserve the raw representation
// and an open fallback for newer or malformed responses, without boxing.
@unboxed
type uploadState =
  | @as("created") Created
  | @as("finishing") Finishing
  | @as("completed") Completed
  | @as("failed") Failed
  | @as("aborted") Aborted
  | @as("expired") Expired
  | Unknown(string)

@get external state: status => uploadState = "state"
@get external completedJobIdNullable: status => Nullable.t<string> = "completedJobId"
@get external jobStatusNullable: status => Nullable.t<RescriptAtproto.VideoJob.status> = "jobStatus"
@get external completedJobId: status => string = "completedJobId"
@get external jobStatus: status => RescriptAtproto.VideoJob.status = "jobStatus"
@get external failureReason: status => Nullable.t<string> = "failureReason"
type completed = {completedJobId: string, jobStatus: RescriptAtproto.VideoJob.status}

@module("./multipartRequestNative") @new
external multipartErrorOptional: (string, Nullable.t<string>, Nullable.t<float>) => multipartError =
  "MultipartUploadError"

@get external jobId: status => string = "jobId"
@get external partSizeBytes: status => float = "partSizeBytes"
@get external partCount: status => float = "partCount"
@get external receivedParts: status => array<float> = "receivedParts"
