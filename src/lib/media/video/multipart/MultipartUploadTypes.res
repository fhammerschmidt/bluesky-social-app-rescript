module Client = RescriptAtproto.Client
module Abort = Bindings.Abort
module Job = RescriptAtproto.VideoJob
module Api = MultipartApiTypes

type options = {
  video: MediaVideoTypes.compressedVideo,
  client: Client.t,
  dispatchUrl: Bindings.Url.input,
  setProgress: float => unit,
  signal: Abort.signal,
}

type finishOptions = {
  jobId: string,
  getToken: option<bool> => promise<string>,
  signal: Abort.signal,
  resendMissingParts: array<float> => promise<bool>,
}

@tag("kind")
type action =
  | Completed({value: Job.status})
  | Created({resend: unit => promise<bool>})
  | Finishing({wait: unit => promise<unit>})

type finishPlan = {
  checkAbort: unit => unit,
  getToken: unit => promise<string>,
  tokenReady: unit => unit,
  finish: string => promise<Api.status>,
  jobStatus: Api.status => Job.status,
  status: string => promise<Api.status>,
  inspect: Api.status => action,
  afterResend: bool => MultipartWorkerTypes.decision,
  recover: (string, Bindings.JsPromise.reason) => promise<Job.status>,
}

@module("./multipartWorkerNative")
external createFinishRecovery: (finishOptions => finishPlan) => finishOptions => promise<
  Job.status,
> = "createFinishRecovery"

type transferPlan = {
  run: unit => promise<array<MultipartWorkerTypes.result>>,
  checkAbort: unit => unit,
  recover: (string, Bindings.JsPromise.reason) => promise<Job.status>,
  finish: unit => promise<Job.status>,
  cleanup: unit => unit,
}

type sessionPlan = {
  tokenProvider: MultipartRecoveryTypes.tokenProvider,
  start: string => promise<Api.status>,
  register: Api.status => transferPlan,
}

@module("./multipartWorkerNative")
external createSessionUpload: (options => sessionPlan) => options => promise<Job.status> =
  "createSessionUpload"
