// The native compressor's public result and telemetry are shared host objects.
type skipReason = [#gif | #"below-byte-threshold" | #"no-webcodecs" | #"compress-error-fallback"]

type result = {
  uri: string,
  size: float,
  bytes?: ArrayBuffer.t,
  mimeType: string,
  passthroughReason?: skipReason,
  audioDropped?: bool,
  width?: float,
  height?: float,
  duration?: float,
  codec?: [#h264 | #hevc | #vp9 | #vp8],
}

type metadata = {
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

type options = {
  targetBitrate: float,
  maxSize: float,
  codec: [#auto | #hevc | #h264],
  frameRateCap: float,
  mimeType: Nullable.t<string>,
  fileSize: Nullable.t<float>,
  passthroughBelowBytes: float,
  passthroughGif: bool,
}

type callbacks = {onProgress: Nullable.t<float => unit>, signal: Nullable.t<Abort.signal>}
@module("@bsky.app/video-compressor") external probe: string => promise<metadata> = "probe"

@module("@bsky.app/video-compressor")
external compress: (string, options, callbacks) => promise<result> = "compress"
