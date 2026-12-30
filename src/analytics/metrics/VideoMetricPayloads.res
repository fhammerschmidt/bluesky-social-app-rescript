type skipReason = [#gif | #"below-byte-threshold" | #"no-webcodecs" | #"compress-error-fallback"]

type videoPlaybackFailed = {
  surface: [#feed | #immersiveFeed],
  presentation: [#video | #gif],
  errorClass: string,
  errorMessage: string,
  playlist: string,
}

type videoImpression = {
  postUri?: string,
  postAuthorDid?: string,
  context: [#embed | #immersiveFeed],
  presentation: [#video | #gif],
}

type videoPlaybackStart = {
  postUri?: string,
  postAuthorDid?: string,
  context: [#embed | #immersiveFeed],
  presentation: [#video | #gif],
  autoplay: bool,
}

type videoPlaybackDuration = {
  playbackSessionId: string,
  segmentIndex: float,
  durationMs: float,
  endReason: [
    | #paused
    | #deactivated
    | #backgrounded
    | #buffering
    | #checkpoint
    | #ended
    | #error
    | #unmounted
    | #looped
    | #muteChanged
    | #fullscreenChanged
  ],
  loop: float,
  postUri?: string,
  postAuthorDid?: string,
  context: [#embed | #immersiveFeed],
  presentation: [#video | #gif],
}

type externalEmbedPlayerActivated = {
  postUri?: string,
  postAuthorDid?: string,
  source: string,
  playerType: string,
  mediaType: [#video | #audio | #gif | #other],
}

type videoUploadPicked = {
  uploadId: string,
  engine: string,
  sourceMimeType: Nullable.t<string>,
  sourceBytes: Nullable.t<float>,
  sourceDurationMs: option<float>,
  sourceWidth: Nullable.t<float>,
  sourceHeight: Nullable.t<float>,
}

type videoUploadCompressStarted = {uploadId: string, engine: string, sourceBytes: Nullable.t<float>}

type videoUploadProbed = {
  uploadId: string,
  engine: string,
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

type videoUploadCompressCompleted = {
  uploadId: string,
  engine: string,
  bytesIn: Nullable.t<float>,
  bytesOut: float,
  outputMimeType: string,
  elapsedMs: float,
}

type videoUploadCompressSkipped = {
  uploadId: string,
  engine: string,
  skipReason: skipReason,
  bytes: float,
  mimeType: string,
  elapsedMs: float,
}

type videoUploadCompressFailed = {
  uploadId: string,
  engine: string,
  errorClass: string,
  errorMessage: string,
  elapsedMs: float,
}

type videoUploadUploadStarted = {uploadId: string, engine: string, bytes: float}

type videoUploadUploadCompleted = {
  uploadId: string,
  engine: string,
  jobId: string,
  bytes: float,
  elapsedMs: float,
  throughputBytesPerSec: float,
}

type videoUploadUploadFailed = {
  uploadId: string,
  engine: string,
  bytes: float,
  errorClass: string,
  elapsedMs: float,
}

type videoUploadProcessingStarted = {uploadId: string, engine: string, jobId: string}

type videoUploadProcessingCompleted = {
  uploadId: string,
  engine: string,
  jobId: string,
  elapsedMs: float,
}

type videoUploadProcessingFailed = {
  uploadId: string,
  engine: string,
  jobId: string,
  errorClass: string,
  elapsedMs: float,
}

type videoUploadPublished = {uploadId: string, engine: string, jobId: string, totalElapsedMs: float}

type videoUploadAbandoned = {
  uploadId: string,
  engine: string,
  phase: [#compress | #upload | #processing],
  jobId: option<string>,
  elapsedInPhaseMs: float,
}
