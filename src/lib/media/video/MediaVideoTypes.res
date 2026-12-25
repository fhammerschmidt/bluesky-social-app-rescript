type compressedVideo = BlueskyVideoCompressor.result

type compressionOptions = {
  onProgress: Nullable.t<float => unit>,
  signal: Nullable.t<Abort.signal>,
  onProbe: Nullable.t<VideoTelemetry.metadata => unit>,
}

@module("./errors") @instanceOf("VideoTooLargeError")
type tooLargeError = private JsError.t

@module("./errors") @new external tooLargeError: unit => tooLargeError = "VideoTooLargeError"
