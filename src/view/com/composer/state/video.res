module Types = ComposerVideoTypes
module P = VideoProcessTypes
module V = Bindings.JsValue
module Abort = Bindings.Abort

let \"NO_VIDEO" = ComposerVideoState.\"NO_VIDEO"
let createVideoState = ComposerVideoState.createVideoState
let videoReducer = ComposerVideoState.videoReducer

let wait = ms => Promise.make((resolve, _) => Bindings.Timer.setTimeout(resolve, ms)->ignore)

let processVideo = P.createProcessor((
  asset,
  dispatch,
  client,
  dispatchUrl,
  signal,
  i18n,
  telemetry,
) => {
  {
    compress: () => {
      telemetry.compressStarted()
      VideoCompress.compressVideo(
        asset,
        Nullable.make({
          MediaVideoTypes.onProgress: Nullable.make(num =>
            dispatch(Types.UpdateProgress({progress: Math.trunc(num * 100.) / 100., signal}))
          ),
          signal: Nullable.make(signal),
          onProbe: Nullable.make(metadata => telemetry.probed(metadata)),
        }),
      )
    },
    compressFailed: reason =>
      switch VideoProcessErrors.getCompressErrorMessage(reason, i18n) {
      | Null.Value(message) =>
        telemetry.compressFailed(reason)
        dispatch(Types.ToError({error: message, signal}))
      | Null => ()
      },
    compressed: video => {
      if V.isTruthy(video.passthroughReason) {
        telemetry.compressSkipped({
          size: video.size,
          mimeType: video.mimeType,
          skipReason: P.skipReason(video),
        })
      } else {
        telemetry.compressCompleted({size: video.size, mimeType: video.mimeType})
      }
      dispatch(
        Types.CompressingToUploading({
          video,
          compressionSkipped: VideoProgress.didSkipVideoCompression(video.passthroughReason),
          signal,
        }),
      )
    },
    upload: video => {
      telemetry.uploadStarted(video.size)
      Upload.uploadVideo({
        video,
        client,
        dispatchUrl,
        signal,
        i18n,
        setProgress: progress => dispatch(Types.UpdateProgress({progress, signal})),
      })
    },
    uploadFailed: reason =>
      switch VideoProcessErrors.getUploadErrorMessage(reason, i18n) {
      | Null.Value(message) =>
        telemetry.uploadFailed(reason)
        dispatch(Types.ToError({error: message, signal}))
      | Null => ()
      },
    processing: uploadResponse => {
      let jobId = P.jobId(uploadResponse)
      telemetry.uploadCompleted(jobId)
      telemetry.processingStarted(jobId)
      dispatch(Types.UploadingToProcessing({jobId, signal}))
      let pollFailures = ref(0)
      {
        aborted: () => Abort.aborted(signal),
        poll: () => {
          let videoClient = VideoUtil.createTokenlessVideoServiceClient()
          () => RescriptAtproto.Client.call(videoClient, P.getJobStatus, {jobId: jobId})
        },
        readStatus: reply => reply.jobStatus,
        statusRead: () => pollFailures := 0,
        inspect: status => {
          if P.state(status) === "JOB_STATE_COMPLETED" {
            let blob = P.blob(status)
            if !V.isTruthy(blob) {
              JsExn.throw(JsError.make("Job completed, but did not return a blob"))
            }
            blob
          } else if P.state(status) === "JOB_STATE_FAILED" {
            let message = switch P.error(status) {
            | Nullable.Value(message) => message
            | _ => "Job failed to process"
            }
            JsExn.throw(JsError.make(message))
          } else {
            Nullable.undefined
          }
        },
        failed: (status, reason) => {
          if !V.isTruthy(status) {
            pollFailures := pollFailures.contents + 1
          }
          if !V.isTruthy(status) && pollFailures.contents < 50 {
            Some(wait(5000.))
          } else {
            P.logger->P.logError("Error processing video", {safeMessage: reason})
            telemetry.processingFailed(reason)
            let (failureCode, message) = switch status {
            | Nullable.Value(status) => (P.failureCode(status), P.error(status))
            | _ => (Nullable.undefined, Nullable.undefined)
            }
            dispatch(
              Types.ToError({
                error: VideoProcessErrors.getProcessingErrorMessage(failureCode, message, i18n),
                signal,
              }),
            )
            None
          }
        },
        update: (status, blob) =>
          switch blob {
          | Nullable.Value(blob) if V.isTruthy(blob) =>
            telemetry.processingCompleted()
            dispatch(Types.ToDone({blobRef: blob, signal}))
          | _ => dispatch(Types.UpdateJobStatus({jobStatus: status, signal}))
          },
        more: status =>
          P.state(status) !== "JOB_STATE_COMPLETED" && P.state(status) !== "JOB_STATE_FAILED",
        wait: () => wait(1500.),
      }
    },
  }
})
