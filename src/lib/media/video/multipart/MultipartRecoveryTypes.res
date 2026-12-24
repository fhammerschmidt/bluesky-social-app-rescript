module Client = RescriptAtproto.Client
module Abort = Bindings.Abort
module Api = MultipartApiTypes

type retryPlan<'result> = {
  maxAttempts: float,
  beforeAttempt: unit => unit,
  attempt: unit => promise<'result>,
  failed: (MultipartUtils.reason, float) => MultipartWorkerTypes.decision,
}

@module("./multipartWorkerNative")
external createRetryLoop: ('args => retryPlan<'result>) => 'args => promise<'result> =
  "createPartRetry"

type cleanupPlan<'result> = {
  run: unit => promise<'result>,
  failed: float => option<promise<unit>>,
  cleanup: unit => unit,
}

@module("./multipartWorkerNative")
external retryWithCleanup: (float, float => cleanupPlan<'result>) => promise<'result> =
  "retryWithCleanup"

type statusArgs = {jobId: string, token: string, signal: Abort.signal}

type authArgs = {
  client: Client.t,
  dispatchUrl: Bindings.Url.input,
  exp: float,
  signal: Abort.signal,
}

@module("#/lib/strings/errors") external shouldRetryError: unknown => bool = "shouldRetryError"

@unboxed type tokenReturn = Immediate(string) | Awaited(Bindings.JsPromise.nativePromise<string>)
// Both cases are native async return values; the Promise case is adopted,
// not awaited and rebuilt. The native .then/.finally chain is a real Promise.
external tokenPromise: promise<string> => Bindings.JsPromise.nativePromise<string> = "%identity"

external assimilate: (option<bool> => promise<tokenReturn>) => option<bool> => promise<string> =
  "%identity"

type tokenProvider = {get: option<bool> => promise<string>}
