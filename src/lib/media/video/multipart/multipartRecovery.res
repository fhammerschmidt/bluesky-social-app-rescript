module Api = MultipartApiTypes
module Types = MultipartRecoveryTypes
module Abort = Bindings.Abort
module Value = Bindings.JsValue

let throwIfAborted = signal =>
  if Abort.aborted(signal) {
    JsExn.throw(Api.abortError())
  }

let retryStatus = Types.createRetryLoop(({Types.jobId: jobId, token, signal}: Types.statusArgs) => {
  maxAttempts: 3.,
  beforeAttempt: () => (),
  attempt: () => MultipartApi.getUploadStatus(jobId, token, Nullable.make(signal)),
  failed: (error, attempt) => {
    throwIfAborted(signal)
    if !MultipartUtils.isRetryableMultipartError(error) {
      {MultipartWorkerTypes.retry: false, wait: None}
    } else {
      {
        retry: true,
        wait: attempt < 3.
          ? Some(MultipartUtils.delay(500. * Math.pow(2., ~exp=attempt - 1.), signal))
          : None,
      }
    }
  },
})

let getUploadStatusWithRetry = (jobId, token, signal) => retryStatus({jobId, token, signal})

let abortUploadWithRetry = (jobId, token) => {
  let maxAttempts = Int.toFloat(Constants.\"MULTIPART_ABORT_ATTEMPTS")
  Types.retryWithCleanup(maxAttempts, attempt => {
    let controller = Abort.make()
    let timer = Bindings.Timer.setTimeout(
      () => Abort.abort(controller),
      Int.toFloat(Constants.\"MULTIPART_ABORT_TIMEOUT_MS"),
    )
    {
      run: () => MultipartApi.abortUpload(jobId, token, Nullable.make(Abort.signal(controller))),
      failed: _ =>
        attempt < maxAttempts
          ? Some(
              MultipartUtils.delay(
                MultipartUtils.retryDelayMs(attempt),
                Abort.signal(Abort.make()),
              ),
            )
          : None,
      cleanup: () => Bindings.Timer.clearTimeout(timer),
    }
  })
}

// Release a failed reservation, but preserve a race with service completion.
let abortThenRethrowOrResolve = async (jobId, token, cause) => {
  let result = await abortUploadWithRetry(jobId, token)
  if Api.state(result) == "aborted" {
    switch cause {
    | Bindings.JsPromise.Error(_) => Bindings.NativeControl.raiseReason(cause)
    | _ =>
      JsExn.throw(
        Api.multipartErrorOptional(
          "Multipart upload failed",
          Nullable.undefined,
          Nullable.undefined,
        ),
      )
    }
  } else {
    let completed = if (
      Api.state(result) == "completed" && Value.isTruthy(Api.completedJobIdNullable(result))
    ) {
      let status = await MultipartApi.getUploadStatus(jobId, token, Nullable.undefined)
      MultipartApi.completedStatus(status)
    } else {
      None
    }
    switch completed {
    | Some(completed) => completed.jobStatus
    | None =>
      let message = switch Api.failureReason(result) {
      | Nullable.Value(reason) if Value.isTruthy(reason) => reason
      | _ => `Multipart upload ${Api.state(result)}`
      }
      let code = Api.state(result) == "failed" ? Nullable.make("UploadFailed") : Nullable.undefined
      JsExn.throw(Api.multipartErrorOptional(message, code, Nullable.undefined))
    }
  }
}

let retryAuth = Types.createRetryLoop((
  {Types.client: client, dispatchUrl, exp, signal}: Types.authArgs,
) => {
  maxAttempts: 3.,
  beforeAttempt: () => throwIfAborted(signal),
  attempt: () =>
    VideoUploadShared.getServiceAuthToken({
      client,
      dispatchUrl: Some(dispatchUrl),
      lxm: "com.atproto.repo.uploadBlob",
      aud: None,
      exp: Some(exp),
    }),
  failed: (error, attempt) => {
    throwIfAborted(signal)
    let retry = switch error {
    | MultipartUtils.TypeError(_) => true
    | _ => Types.shouldRetryError(Value.toUnknown(error))
    }
    if retry {
      {
        retry: true,
        wait: attempt < 3.
          ? Some(MultipartUtils.delay(500. * Math.pow(2., ~exp=attempt - 1.), signal))
          : None,
      }
    } else {
      {retry: false, wait: None}
    }
  },
})

let createTokenProvider = (client, dispatchUrl, signal): Types.tokenProvider => {
  let token = ref(None)
  let expiresAt = ref(0.)
  let refresh = ref(None)
  let get = Types.assimilate(async forceRefresh => {
    switch token.contents {
    | Some(token)
      if !Value.isTruthy(forceRefresh) &&
      Value.isTruthy(token) &&
      Date.now() < expiresAt.contents - 60000. =>
      Types.Immediate(token)
    | _ =>
      let pending = switch refresh.contents {
      | Some(pending) => pending
      | None =>
        let exp = VideoUploadShared.serviceAuthExp(None)
        let pending =
          retryAuth({client, dispatchUrl, exp, signal})
          ->Bindings.JsPromise.thenMap(nextToken => {
            token := Some(nextToken)
            expiresAt := exp * 1000.
            nextToken
          })
          ->Bindings.JsPromise.finallyDo(() => refresh := None)
        refresh := Some(pending)
        pending
      }
      Types.Awaited(Types.tokenPromise(pending))
    }
  })
  {get: get}
}
