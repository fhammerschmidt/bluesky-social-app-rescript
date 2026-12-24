module Compressor = Bindings.BlueskyVideoCompressor
module Picker = Bindings.ExpoImagePicker
module V = Bindings.JsValue

type options = {
  onProgress: Nullable.t<float => unit>,
  signal: Nullable.t<Bindings.Abort.signal>,
  onProbe: Nullable.t<VideoTelemetry.metadata => unit>,
}

@tag("kind")
type decision =
  | Skip({value: MediaVideoTypes.compressedVideo})
  | Encode({
      run: unit => promise<MediaVideoTypes.compressedVideo>,
      failed: Bindings.JsPromise.reason => MediaVideoTypes.compressedVideo,
    })

type plan = {
  shouldProbe: unit => bool,
  probe: unit => promise<Compressor.metadata>,
  probed: Compressor.metadata => unit,
  probeFailed: Bindings.JsPromise.reason => unit,
  choose: unit => decision,
}

@module("./videoCompressionControl")
external createNativeCompressor: ((Picker.asset, Nullable.t<options>) => plan) => (
  Picker.asset,
  Nullable.t<options>,
) => promise<MediaVideoTypes.compressedVideo> = "createNativeCompressor"

type logger
type details = {safeMessage: Bindings.JsPromise.reason}
@module("#/logger") external logger: logger = "logger"
@send external debug: (logger, string, details) => unit = "debug"
@send external error: (logger, string, details) => unit = "error"

@module("#/lib/constants")
external supportedMimeTypes: array<Nullable.t<string>> = "SUPPORTED_MIME_TYPES"

@module("#/lib/constants") external maxSize: float = "VIDEO_MAX_SIZE"
let minSizeForCompression = 25. * 1024. * 1024.

let mimeType = asset =>
  switch Picker.mimeType(asset) {
  | Nullable.Value(mimeType) => mimeType
  | _ => "video/mp4"
  }

let compressVideo = createNativeCompressor((file, options) => {
  let (onProgress, signal, onProbe) = switch options {
  | Nullable.Value(options) if V.isTruthy(options) => (
      options.onProgress,
      options.signal,
      options.onProbe,
    )
  | _ => (Nullable.undefined, Nullable.undefined, Nullable.undefined)
  }
  {
    shouldProbe: () => V.isTruthy(onProbe) && Picker.mimeType(file) !== Nullable.make("image/gif"),
    probe: () => Compressor.probe(Picker.uri(file)),
    probed: metadata =>
      switch onProbe {
      | Nullable.Value(callback) => callback(metadata :> VideoTelemetry.metadata)
      | _ => ()
      },
    probeFailed: reason => logger->debug("video probe failed", {safeMessage: reason}),
    choose: () => {
      if Picker.mimeType(file) === Nullable.make("image/gif") {
        Skip({
          value: {
            uri: Picker.uri(file),
            size: switch Picker.fileSize(file) {
            | Nullable.Value(size) => size
            | _ => -1.
            },
            mimeType: "image/gif",
            passthroughReason: #gif,
          },
        })
      } else {
        // Pre-check threshold before invoking the native encoder.
        let acceptable = supportedMimeTypes->Array.includes(Picker.mimeType(file))
        if (
          acceptable &&
          !Nullable.isNullable(Picker.fileSize(file)) &&
          Picker.requiredFileSize(file) < minSizeForCompression
        ) {
          Skip({
            value: {
              uri: Picker.uri(file),
              size: Picker.requiredFileSize(file),
              mimeType: mimeType(file),
              passthroughReason: #"below-byte-threshold",
            },
          })
        } else {
          Encode({
            run: () =>
              Compressor.compress(
                Picker.uri(file),
                {
                  targetBitrate: VideoCompressionConstants.\"COMPRESSION_TARGET_BITRATE",
                  maxSize: VideoCompressionConstants.\"COMPRESSION_MAX_DIMENSION",
                  codec: #auto,
                  frameRateCap: 30.,
                  mimeType: Picker.mimeType(file),
                  fileSize: Picker.fileSize(file),
                  passthroughBelowBytes: 0.,
                  passthroughGif: false,
                },
                {onProgress, signal},
              ),
            failed: reason => {
              let aborted = switch signal {
              | Nullable.Value(signal) => Bindings.Abort.aborted(signal)
              | _ => false
              }
              if (
                aborted ||
                !acceptable ||
                Nullable.isNullable(Picker.fileSize(file)) ||
                Picker.requiredFileSize(file) > maxSize
              ) {
                Bindings.NativeControl.raiseReason(reason)
              } else {
                logger->error("Error compressing video, uploading original", {safeMessage: reason})
                {
                  uri: Picker.uri(file),
                  size: Picker.requiredFileSize(file),
                  mimeType: mimeType(file),
                  passthroughReason: #"compress-error-fallback",
                }
              }
            },
          })
        }
      }
    },
  }
})
