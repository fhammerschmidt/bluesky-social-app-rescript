module Bunny = MediaBunny
module Blob = BrowserMedia
module JsValue = Bindings.JsValue
module Web = VideoCompressionWebTypes
module Helpers = VideoCompressionWebHelpers
module Picker = ExpoImagePicker
module Abort = Bindings.Abort
module Constants = VideoCompressionConstants

type options = MediaVideoTypes.compressionOptions

let mimeType = blob => {
  let value = Blob.blobType(blob)
  JsValue.isTruthy(value) ? value : "video/mp4"
}

let doCompression = Web.createWebEncoder(MediaBunnyLoader.loadMediaBunny, (
  blob,
  originalUri,
  opts,
) => {
  let onProgress = opts.onProgress
  let signal = opts.signal
  module_ => {
    let input = Bunny.createInput(module_, blob)
    {
      video: () => Bunny.primaryVideoTrack(input),
      requireVideo: video =>
        switch video {
        | Nullable.Value(video) if JsValue.isTruthy(video) => video
        | _ =>
          Bunny.dispose(input)
          JsExn.throw(JsError.make("No video track found"))
        },
      audio: () => Bunny.primaryAudioTrack(input),
      dimensions: (video, audio) => {
        let dimensions = Helpers.calculateDimensions(
          Bunny.displayWidth(video),
          Bunny.displayHeight(video),
          Constants.\"COMPRESSION_MAX_DIMENSION",
        )
        Web.logger->Web.debugDimensions(
          "compress: video dimensions",
          {
            original: {width: Bunny.displayWidth(video), height: Bunny.displayHeight(video)},
            target: dimensions,
            audioCodec: switch audio {
            | Nullable.Value(audio) => Bunny.audioCodec(audio)
            | _ => Nullable.undefined
            },
          },
        )
        dimensions
      },
      videoCodec: dimensions =>
        Helpers.findEncodableVideoCodec(dimensions.width, dimensions.height),
      requireCodec: codec =>
        switch codec {
        | Null.Value(codec) if JsValue.isTruthy(codec) => codec
        | _ =>
          Bunny.dispose(input)
          JsExn.throw(JsError.make("No supported video codec available"))
        },
      audioCodec: (audio, codec) => Helpers.findEncodableAudioCodec(audio, codec.useWebM),
      conversion: (dimensions, audioTrack, codec, audioCodec) => {
        Web.logger->Web.debugCodecs(
          "compress: using codecs",
          {
            video: codec.codec,
            audio: switch audioCodec {
            | Null.Value(info) => (info.codec :> string)
            | Null => "none"
            },
            useWebM: codec.useWebM,
          },
        )
        let target = Bunny.createTarget(module_)
        let format = codec.useWebM
          ? Bunny.createWebMFormat(module_)
          : Bunny.createMp4Format(module_)
        let output = Bunny.createOutput(module_, format, target)

        // If audio exists but cannot be encoded, retain the original input.
        if JsValue.isTruthy(audioTrack) && !JsValue.isTruthy(audioCodec) {
          Bunny.dispose(input)
          let codec = switch audioTrack {
          | Nullable.Value(track) =>
            Bunny.audioCodec(track)->Nullable.toOption->Option.getOr("unknown")
          | _ => "unknown"
          }
          JsExn.throw(JsError.make(`Cannot encode audio codec: ${codec}`))
        }
        {
          init: () =>
            Bunny.init(
              Bunny.conversionClass(module_),
              {
                input,
                output,
                video: {
                  codec: codec.codec,
                  bitrate: Constants.\"COMPRESSION_TARGET_BITRATE",
                  width: dimensions.width,
                  height: dimensions.height,
                  fit: #contain,
                },
                audio: switch audioCodec {
                | Null.Value(info) if JsValue.isTruthy(info) => Some({codec: info.codec})
                | _ => None
                },
              },
            ),
          configure: conversion => {
            switch onProgress {
            | Nullable.Value(callback) if JsValue.isTruthy(callback) =>
              Bunny.setProgress(conversion, callback)
            | _ => ()
            }
            switch signal {
            | Nullable.Value(signal) if JsValue.isTruthy(signal) =>
              Abort.addEventListener(
                signal,
                "abort",
                () => {
                  Web.logger->Web.debugMessage("compress: cancelled")
                  Bunny.cancel(conversion)->ignore
                },
                {once: true},
              )
            | _ => ()
            }
            Web.logger->Web.debugMessage("compress: starting conversion")
            let startTime = Timer.performanceNow()
            {
              run: () => Bunny.execute(conversion),
              complete: () => {
                let elapsed = Timer.performanceNow() - startTime
                let bytes = switch Bunny.buffer(target) {
                | Nullable.Value(bytes) if JsValue.isTruthy(bytes) => bytes
                | _ =>
                  // A null buffer after successful execute is recoverable by the original fallback.
                  let err = JsError.make("Compression produced empty output")
                  Web.logger->Web.logErrorValue(err, dict{})
                  JsExn.throw(err)
                }
                let mimeType = codec.useWebM ? "video/webm" : "video/mp4"
                let savedBytes = Blob.blobSize(blob) - Int.toFloat(ArrayBuffer.byteLength(bytes))
                let savedPercent =
                  (savedBytes / Blob.blobSize(blob) * 100.)->Float.toFixed(~digits=1)
                Web.logger->Web.debugComplete(
                  "compress: completed",
                  {
                    sourceMime: Blob.blobType(blob),
                    targetMime: mimeType,
                    originalSize: Blob.blobSize(blob),
                    compressedSize: Int.toFloat(ArrayBuffer.byteLength(bytes)),
                    savedBytes,
                    savedPercent: `${savedPercent}%`,
                    elapsedMs: Math.round(elapsed),
                  },
                )
                if Int.toFloat(ArrayBuffer.byteLength(bytes)) > Web.maxSize {
                  JsExn.throw(MediaVideoTypes.tooLargeError())
                }
                {
                  uri: originalUri,
                  size: Int.toFloat(ArrayBuffer.byteLength(bytes)),
                  bytes,
                  mimeType,
                }
              },
            }
          },
        }
      },
      dispose: () => Bunny.dispose(input),
    }
  }
})

let compressVideo = Web.createWebCompressor((asset, options) => {
  let (onProgress, signal, onProbe) = switch options {
  | Nullable.Value(options) if JsValue.isTruthy(options) => (
      options.onProgress,
      options.signal,
      options.onProbe,
    )
  | _ => (Nullable.undefined, Nullable.undefined, Nullable.undefined)
  }
  Web.logger->Web.debugStart(
    "compress: starting",
    {
      uri: Picker.uri(asset)->String.slice(~start=0, ~end=50),
      hasWebCodecs: ComposerVideoMetadata.hasWebCodecs(),
    },
  )
  {
    // Prefer original File over re-fetching its possibly revoked blob URL.
    file: () => Picker.blobFile(asset),
    fetch: () => Fetch.fetchUrl(Picker.uri(asset)),
    readBlob: response => Fetch.blob(response),
    loaded: blob => {
      let isGif = Blob.blobType(blob) === "image/gif"
      let hasCodecs = ComposerVideoMetadata.hasWebCodecs()
      {
        shouldProbe: () => JsValue.isTruthy(onProbe) && !isGif && hasCodecs,
        probe: () => Helpers.probeWithMediaBunny(blob),
        probed: metadata =>
          switch onProbe {
          | Nullable.Value(callback) => callback(metadata)
          | _ => ()
          },
        probeFailed: reason =>
          Web.logger->Web.debugReason("video probe failed", {safeMessage: reason}),
        choose: () => {
          Web.logger->Web.debugFetched(
            "compress: fetched blob",
            {
              size: Blob.blobSize(blob),
              mimeType: Blob.blobType(blob),
              isGif,
              minSizeForCompression: Constants.\"COMPRESSION_MIN_SIZE_BYTES",
            },
          )
          if isGif {
            Web.Skip({reason: #gif})
          } else if !hasCodecs {
            Skip({reason: #"no-webcodecs"})
          } else if Blob.blobSize(blob) < Constants.\"COMPRESSION_MIN_SIZE_BYTES" {
            Skip({reason: #"below-byte-threshold"})
          } else {
            Encode({
              run: () => doCompression(blob, Picker.uri(asset), {onProgress, signal}),
              failed: reason => {
                Web.logger->Web.warnReason(
                  "compress: MediaBunny compression failed, using original",
                  {safeMessage: reason},
                )
                #"compress-error-fallback"
              },
            })
          }
        },
        fallback: reason => {
          Web.logger->Web.debugSkip(
            "compress: skipping compression",
            {
              hasWebCodecs: hasCodecs,
              blobSize: Blob.blobSize(blob),
              minSize: Constants.\"COMPRESSION_MIN_SIZE_BYTES",
              reason,
            },
          )
          if Blob.blobSize(blob) > Web.maxSize {
            JsExn.throw(MediaVideoTypes.tooLargeError())
          }
          let uri = Picker.uri(asset)
          let size = Blob.blobSize(blob)
          {
            bytes: () => Blob.blobArrayBuffer(blob),
            complete: bytes => {
              uri,
              size,
              bytes,
              mimeType: mimeType(blob),
              passthroughReason: reason,
            },
          }
        },
      }
    },
  }
})
