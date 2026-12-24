module Bunny = Bindings.MediaBunny
module Helpers = VideoCompressionWebHelpers
module Blob = Bindings.BrowserMedia
module Types = MediaVideoTypes
module Abort = Bindings.Abort

type encodeOptions = {onProgress: Nullable.t<float => unit>, signal: Nullable.t<Abort.signal>}
type execution = {run: unit => promise<unit>, complete: unit => Types.compressedVideo}

type conversion = {
  init: unit => promise<Bunny.conversion>,
  configure: Bunny.conversion => execution,
}

type encodePlan = {
  video: unit => promise<Nullable.t<Bunny.videoTrack>>,
  requireVideo: Nullable.t<Bunny.videoTrack> => Bunny.videoTrack,
  audio: unit => promise<Nullable.t<Bunny.audioTrack>>,
  dimensions: (Bunny.videoTrack, Nullable.t<Bunny.audioTrack>) => Helpers.dimensions,
  videoCodec: Helpers.dimensions => promise<Null.t<Helpers.videoCodecInfo>>,
  requireCodec: Null.t<Helpers.videoCodecInfo> => Helpers.videoCodecInfo,
  audioCodec: (
    Nullable.t<Bunny.audioTrack>,
    Helpers.videoCodecInfo,
  ) => promise<Null.t<Helpers.audioCodecInfo>>,
  conversion: (
    Helpers.dimensions,
    Nullable.t<Bunny.audioTrack>,
    Helpers.videoCodecInfo,
    Null.t<Helpers.audioCodecInfo>,
  ) => conversion,
  dispose: unit => unit,
}

@module("./videoCompressionWebControl")
external createWebEncoder: (
  unit => promise<Bunny.module_>,
  (Blob.blob, string, encodeOptions) => Bunny.module_ => encodePlan,
) => (Blob.blob, string, encodeOptions) => promise<Types.compressedVideo> = "createWebEncoder"

@tag("kind")
type decision =
  | Skip({reason: VideoTelemetry.skipReason})
  | Encode({
      run: unit => promise<Types.compressedVideo>,
      failed: Bindings.JsPromise.reason => VideoTelemetry.skipReason,
    })

type fallback = {
  bytes: unit => promise<ArrayBuffer.t>,
  complete: ArrayBuffer.t => Types.compressedVideo,
}

type loaded = {
  shouldProbe: unit => bool,
  probe: unit => promise<VideoTelemetry.metadata>,
  probed: VideoTelemetry.metadata => unit,
  probeFailed: Bindings.JsPromise.reason => unit,
  choose: unit => decision,
  fallback: VideoTelemetry.skipReason => fallback,
}

type plan = {
  file: unit => Nullable.t<Blob.blob>,
  fetch: unit => promise<Bindings.Fetch.response>,
  readBlob: Bindings.Fetch.response => promise<Blob.blob>,
  loaded: Blob.blob => loaded,
}

@module("./videoCompressionWebControl")
external createWebCompressor: (
  (Bindings.ExpoImagePicker.asset, Nullable.t<Types.compressionOptions>) => plan
) => (
  Bindings.ExpoImagePicker.asset,
  Nullable.t<Types.compressionOptions>,
) => promise<Types.compressedVideo> = "createWebCompressor"

@module("#/view/com/composer/videos/metadata") external hasWebCodecs: unit => bool = "hasWebCodecs"
@module("#/lib/constants") external maxSize: float = "VIDEO_MAX_SIZE"

type logger
type reasonDetails = {safeMessage: Bindings.JsPromise.reason}
type startDetails = {uri: string, hasWebCodecs: bool}
type fetchedDetails = {size: float, mimeType: string, isGif: bool, minSizeForCompression: float}

type skipDetails = {
  hasWebCodecs: bool,
  blobSize: float,
  minSize: float,
  reason: VideoTelemetry.skipReason,
}

type dimensionsDetails = {
  original: Helpers.dimensions,
  target: Helpers.dimensions,
  audioCodec: Nullable.t<string>,
}

type codecDetails = {video: Bunny.videoCodec, audio: string, useWebM: bool}

type completeDetails = {
  @as("from") sourceMime: string,
  @as("to") targetMime: string,
  originalSize: float,
  compressedSize: float,
  savedBytes: float,
  savedPercent: string,
  elapsedMs: float,
}

@module("#/logger") external logger: logger = "logger"
@send external debugMessage: (logger, string) => unit = "debug"
@send external debugReason: (logger, string, reasonDetails) => unit = "debug"
@send external warnReason: (logger, string, reasonDetails) => unit = "warn"
@send external logErrorValue: (logger, JsError.t, dict<unknown>) => unit = "error"
@send external debugStart: (logger, string, startDetails) => unit = "debug"
@send external debugFetched: (logger, string, fetchedDetails) => unit = "debug"
@send external debugSkip: (logger, string, skipDetails) => unit = "debug"
@send external debugDimensions: (logger, string, dimensionsDetails) => unit = "debug"
@send external debugCodecs: (logger, string, codecDetails) => unit = "debug"
@send external debugComplete: (logger, string, completeDetails) => unit = "debug"
