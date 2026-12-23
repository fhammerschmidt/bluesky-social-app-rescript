module Abort = Bindings.Abort
module Progress = VideoProgress
type asset = Bindings.ExpoImagePicker.asset

type compressedVideo = {
  uri: string,
  mimeType: string,
  size: float,
  bytes?: ArrayBuffer.t,
  passthroughReason?: Progress.skipReason,
}

type captionsTrack = {lang: string, file: Bindings.ExpoFileSystem.browserFile}
type jobStatus = RescriptAtproto.VideoJob.status
type pendingPublish = {blobRef: RescriptAtproto.BlobRef.t}

@tag("type")
type action =
  | @as("compressing_to_uploading")
  CompressingToUploading({
      video: compressedVideo,
      compressionSkipped: bool,
      signal: Abort.signal,
    })
  | @as("uploading_to_processing") UploadingToProcessing({jobId: string, signal: Abort.signal})
  | @as("to_error") ToError({error: string, signal: Abort.signal})
  | @as("to_done") ToDone({blobRef: RescriptAtproto.BlobRef.t, signal: Abort.signal})
  | @as("update_progress") UpdateProgress({progress: float, signal: Abort.signal})
  | @as("update_alt_text") UpdateAltText({altText: string, signal: Abort.signal})
  | @as("update_captions")
  UpdateCaptions({
      updater: array<captionsTrack> => array<captionsTrack>,
      signal: Abort.signal,
    })
  | @as("update_job_status") UpdateJobStatus({jobStatus: jobStatus, signal: Abort.signal})

@tag("status")
type state =
  | @as("error")
  Error({
      progress: float,
      abortController: Abort.controller,
      error: string,
      asset: Null.t<asset>,
      video: Null.t<compressedVideo>,
      jobId: Null.t<string>,
      telemetry: VideoTelemetry.telemetry,
      altText: string,
      captions: array<captionsTrack>,
    })
  | @as("compressing")
  Compressing({
      progress: float,
      abortController: Abort.controller,
      asset: asset,
      telemetry: VideoTelemetry.telemetry,
      altText: string,
      captions: array<captionsTrack>,
    })
  | @as("uploading")
  Uploading({
      progress: float,
      compressionSkipped: bool,
      abortController: Abort.controller,
      asset: asset,
      video: compressedVideo,
      telemetry: VideoTelemetry.telemetry,
      altText: string,
      captions: array<captionsTrack>,
    })
  | @as("processing")
  Processing({
      progress: float,
      abortController: Abort.controller,
      asset: asset,
      video: compressedVideo,
      jobId: string,
      jobStatus: Null.t<jobStatus>,
      telemetry: VideoTelemetry.telemetry,
      altText: string,
      captions: array<captionsTrack>,
    })
  | @as("done")
  Done({
      progress: float,
      abortController: Abort.controller,
      asset: asset,
      video: compressedVideo,
      pendingPublish: pendingPublish,
      telemetry: VideoTelemetry.telemetry,
      altText: string,
      captions: array<captionsTrack>,
    })

type idleState = {
  status: [#idle],
  progress: float,
  abortController: Abort.controller,
  asset: option<asset>,
  video: option<compressedVideo>,
  jobId: option<string>,
  pendingPublish: option<pendingPublish>,
  telemetry: option<VideoTelemetry.telemetry>,
  altText: string,
  captions: array<captionsTrack>,
}
