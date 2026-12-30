module Types = MultipartUploadTypes
module Api = MultipartApiTypes
module Abort = Bindings.Abort
module Recovery = MultipartRecovery
module Value = JsValue

let finishAndRecover = Types.createFinishRecovery((options: Types.finishOptions) => {
  let jobId = options.jobId
  let getToken = options.getToken
  let signal = options.signal
  let resendMissingParts = options.resendMissingParts
  let createdFailures = ref(0)
  let forceTokenRefresh = ref(true)
  {
    checkAbort: () => Recovery.throwIfAborted(signal),
    getToken: () => getToken(Some(forceTokenRefresh.contents)),
    tokenReady: () => forceTokenRefresh := false,
    finish: token => MultipartApi.finishUpload(jobId, token, signal),
    jobStatus: status => Api.jobStatus(status),
    status: token => Recovery.getUploadStatusWithRetry(jobId, token, signal),
    inspect: status =>
      switch MultipartApi.completedStatus(status) {
      | Some(completed) => Types.Completed({value: completed.jobStatus})
      | None =>
        switch Api.state(status) {
        | Api.Created =>
          Types.Created({resend: () => resendMissingParts(Api.receivedParts(status))})
        | Finishing => Types.Finishing({wait: () => MultipartUtils.delay(1000., signal)})
        | Failed =>
          let message = switch Api.failureReason(status) {
          | Nullable.Value(reason) if Value.isTruthy(reason) => reason
          | _ => "Multipart upload failed"
          }
          JsExn.throw(
            Api.multipartErrorOptional(message, Nullable.make("UploadFailed"), Nullable.undefined),
          )
        | Aborted | Expired =>
          let message = `Multipart upload ${(Api.state(status) :> string)}`
          let code = Api.state(status) === Aborted ? "UploadAborted" : "UploadExpired"
          JsExn.throw(Api.multipartErrorOptional(message, Nullable.make(code), Nullable.undefined))
        | Completed =>
          JsExn.throw(
            Api.multipartErrorOptional(
              "Multipart upload completed without a job status",
              Nullable.make("InvalidUploadStatus"),
              Nullable.undefined,
            ),
          )
        | Unknown(_) =>
          JsExn.throw(
            Api.multipartErrorOptional(
              "Multipart upload returned an unknown status",
              Nullable.make("InvalidUploadStatus"),
              Nullable.undefined,
            ),
          )
        }
      },
    afterResend: resent => {
      if Value.isTruthy(resent) {
        createdFailures := 0
        {retry: true, wait: None}
      } else {
        createdFailures := createdFailures.contents + 1
        if createdFailures.contents < MultipartConstants.\"MULTIPART_FINISH_ATTEMPTS" {
          {
            retry: true,
            wait: Some(
              MultipartUtils.delay(
                500. * Math.pow(2., ~exp=Int.toFloat(createdFailures.contents - 1)),
                signal,
              ),
            ),
          }
        } else {
          {retry: false, wait: None}
        }
      }
    },
    recover: (token, error) => Recovery.abortThenRethrowOrResolve(jobId, token, error),
  }
})

let uploadVideoMultipart = Types.createSessionUpload((options: Types.options) => {
  let video = options.video
  let client = options.client
  let dispatchUrl = options.dispatchUrl
  let setProgress = options.setProgress
  let signal = options.signal
  Recovery.throwIfAborted(signal)
  let tokenProvider = Recovery.createTokenProvider(client, dispatchUrl, signal)
  {
    tokenProvider,
    start: token => {
      let name = `${Bindings.Nanoid.nonSecureWithSize(12)}.${VideoUtil.mimeToExt(video.mimeType)}`
      MultipartApi.startUpload({token, video: (video :> Api.video), name, signal})
    },
    register: session => {
      let jobId = Api.jobId(session)
      let abortOnCancel = () => {
        tokenProvider.get(None)
        ->JsPromise.thenMap(currentToken =>
          MultipartApi.abortUpload(jobId, currentToken, Nullable.undefined)
        )
        ->JsPromise.catchRaw(_ => ())
        ->ignore
      }
      Abort.addEventListener(signal, "abort", abortOnCancel, {once: true})
      let reader = ref(Nullable.undefined)
      let parts = ref([])
      {
        run: () => {
          let activeReader = ReadChunk.createChunkReader(video)
          reader := Nullable.make(activeReader)
          parts := PlanParts.planParts(video.size, Api.partSizeBytes(session))
          if Int.toFloat(Array.length(parts.contents)) != Api.partCount(session) {
            JsExn.throw(JsError.make("Video service returned an invalid multipart plan"))
          }
          UploadParts.uploadParts({
            parts: parts.contents,
            reader: activeReader,
            uploadPart: UploadPart.createUploadPart(jobId, tokenProvider.get),
            totalBytes: video.size,
            setProgress,
            signal,
          })
        },
        checkAbort: () => Recovery.throwIfAborted(signal),
        recover: (token, error) => Recovery.abortThenRethrowOrResolve(jobId, token, error),
        finish: () => {
          switch reader.contents {
          | Nullable.Value(activeReader) if Value.isTruthy(activeReader) =>
            finishAndRecover({
              jobId,
              getToken: tokenProvider.get,
              signal,
              resendMissingParts: async receivedPartNumbers => {
                let missing = PlanParts.getMissingParts(parts.contents, receivedPartNumbers)
                if Array.length(missing) == 0 {
                  false
                } else {
                  let missingBytes = missing->Array.reduce(0., (sum, part) => sum + part.size)
                  let completedBytes = video.size - missingBytes
                  let _ = await UploadParts.uploadParts({
                    parts: missing,
                    reader: activeReader,
                    uploadPart: UploadPart.createUploadPart(jobId, tokenProvider.get),
                    totalBytes: missingBytes,
                    setProgress: progress =>
                      setProgress((completedBytes + progress * missingBytes) / video.size),
                    signal,
                  })
                  true
                }
              },
            })
          | _ => JsExn.throw(JsError.make("Video chunk reader is unavailable"))
          }
        },
        cleanup: () => {
          switch reader.contents {
          | Nullable.Value(reader) => reader.close()
          | _ => ()
          }
          Abort.removeEventListener(signal, "abort", abortOnCancel)
        },
      }
    },
  }
})
