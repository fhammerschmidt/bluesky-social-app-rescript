module Abort = Bindings.Abort
module V = Bindings.JsValue
module Progress = VideoProgress
module T = ComposerVideoTypes
type asset = ComposerVideoTypes.asset
type action = ComposerVideoTypes.action
type state = ComposerVideoTypes.state
type idleState = T.idleState
type compressedVideo = T.compressedVideo
type captionsTrack = T.captionsTrack
type jobStatus = T.jobStatus

@val @scope("Object") external freeze: 'a => 'a = "freeze"

let noopController = Abort.make()
noopController->Abort.abort

let \"NO_VIDEO": idleState = freeze({
  T.status: #idle,
  progress: 0.,
  abortController: noopController,
  asset: None,
  video: None,
  jobId: None,
  pendingPublish: None,
  telemetry: None,
  altText: "",
  captions: [],
})

let createVideoState = (asset, abortController, telemetry) => T.Compressing({
  progress: 0.,
  abortController,
  asset,
  telemetry,
  altText: "",
  captions: [],
})

// Every state and action variant owns these common fields. Read them directly
// so reference identity and stale-signal checks are unchanged.
@get external signal: action => Abort.signal = "signal"
@get external actionName: action => string = "type"
@get external status: state => string = "status"
@get external progressPhase: state => Progress.phase = "status"
@get external progress: state => float = "progress"
@get external abortController: state => Abort.controller = "abortController"
@get external telemetry: state => VideoTelemetry.telemetry = "telemetry"
@get external altText: state => string = "altText"
@get external captions: state => array<captionsTrack> = "captions"

@get external asset: state => Nullable.t<asset> = "asset"
@get external video: state => Nullable.t<compressedVideo> = "video"
@get external jobId: state => Nullable.t<string> = "jobId"
@get external activeAsset: state => asset = "asset"
@get external activeVideo: state => compressedVideo = "video"
@get external compressionSkipped: state => bool = "compressionSkipped"

// These payload reads are private and guarded by the matching foreign action
// tag below. A string dispatch retains the original fallback for unknown
// actions and preserves JS property evaluation order across open spreads.
@get external actionError: action => string = "error"
@get external actionProgress: action => float = "progress"
@get external actionAltText: action => string = "altText"
@send external actionUpdater: (action, array<captionsTrack>) => array<captionsTrack> = "updater"
@get external actionVideo: action => compressedVideo = "video"
@get external actionCompressionSkipped: action => bool = "compressionSkipped"
@get external actionJobId: action => string = "jobId"
@get external actionJobStatus: action => jobStatus = "jobStatus"
@get external actionBlobRef: action => RescriptAtproto.BlobRef.t = "blobRef"
@get external jobProgress: jobStatus => option<float> = "progress"
@get external jobProgressValue: jobStatus => float = "progress"

let nullOrValue = value =>
  switch value {
  | Nullable.Value(value) => Null.make(value)
  | _ => Null.null
  }

// The original updates spread an open JS state object. Closed record/variant
// reconstruction would discard unknown enumerable fields (including symbols).
// Only these representation-preserving views cross the tagged spread boundary.
external openState: state => dict<unknown> = "%identity"
external closeState: dict<unknown> => state = "%identity"

let unexpected = (state, action) => {
  Console.error(
    "Unexpected video action (" ++ actionName(action) ++ ") while in " ++ status(state) ++ " state",
  )
  state
}

let videoReducer = (state, action) => {
  // Reject callbacks from an aborted or replaced asynchronous operation.
  if action->signal->Abort.aborted || action->signal !== state->abortController->Abort.signal {
    state
  } else {
    switch actionName(action) {
    | "to_error" =>
      T.Error({
        progress: state->progress,
        abortController: state->abortController,
        error: action->actionError,
        asset: state->asset->nullOrValue,
        video: state->video->nullOrValue,
        jobId: state->jobId->nullOrValue,
        telemetry: state->telemetry,
        altText: state->altText,
        captions: state->captions,
      })
    | "update_progress" =>
      if status(state) == "compressing" || status(state) == "uploading" {
        let phase =
          status(state) == "uploading" && state->compressionSkipped
            ? #uploadingWithoutCompression
            : state->progressPhase
        closeState(
          dict{
            ...openState(state),
            "progress": V.toUnknown(
              Progress.advanceVideoProgress(state->progress, phase, action->actionProgress),
            ),
          },
        )
      } else {
        unexpected(state, action)
      }
    | "update_alt_text" =>
      closeState(
        dict{
          ...openState(state),
          "altText": V.toUnknown(action->actionAltText),
        },
      )
    | "update_captions" =>
      closeState(
        dict{
          ...openState(state),
          "captions": V.toUnknown(action->actionUpdater(state->captions)),
        },
      )
    | "compressing_to_uploading" =>
      if status(state) == "compressing" {
        T.Uploading({
          progress: Progress.videoProgressForPhase(
            action->actionCompressionSkipped ? #uploadingWithoutCompression : #uploading,
            0.,
          ),
          compressionSkipped: action->actionCompressionSkipped,
          abortController: state->abortController,
          asset: state->activeAsset,
          video: action->actionVideo,
          telemetry: state->telemetry,
          altText: state->altText,
          captions: state->captions,
        })
      } else {
        state
      }
    | "uploading_to_processing" =>
      if status(state) == "uploading" {
        T.Processing({
          progress: Progress.videoProgressForPhase(#processing, 0.),
          abortController: state->abortController,
          asset: state->activeAsset,
          video: state->activeVideo,
          jobId: action->actionJobId,
          jobStatus: Null.null,
          telemetry: state->telemetry,
          altText: state->altText,
          captions: state->captions,
        })
      } else {
        unexpected(state, action)
      }
    | "update_job_status" =>
      if status(state) == "processing" {
        closeState(
          dict{
            ...openState(state),
            "jobStatus": V.toUnknown(action->actionJobStatus),
            "progress": V.toUnknown(
              if action->actionJobStatus->jobProgress->Option.isSome {
                Progress.advanceVideoProgress(
                  state->progress,
                  #processing,
                  action->actionJobStatus->jobProgressValue /. 100.,
                )
              } else {
                state->progress
              },
            ),
          },
        )
      } else {
        unexpected(state, action)
      }
    | "to_done" =>
      if status(state) == "processing" {
        T.Done({
          progress: 1.,
          abortController: state->abortController,
          asset: state->activeAsset,
          video: state->activeVideo,
          pendingPublish: {blobRef: action->actionBlobRef},
          telemetry: state->telemetry,
          altText: state->altText,
          captions: state->captions,
        })
      } else {
        unexpected(state, action)
      }
    | _ => unexpected(state, action)
    }
  }
}
