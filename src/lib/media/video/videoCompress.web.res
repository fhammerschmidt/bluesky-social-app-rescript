module Bunny = Bindings.MediaBunny
module Blob = Bindings.BrowserMedia
module V = Bindings.JsValue
module W = VideoCompressionWebTypes
module Helpers = VideoCompressionWebHelpers
module Picker = Bindings.ExpoImagePicker
module Abort = Bindings.Abort
module Constants = VideoCompressionConstants

type options = MediaVideoTypes.compressionOptions

let mimeType = blob => {
  let value = Blob.blobType(blob)
  V.isTruthy(value) ? value : "video/mp4"
}

let doCompression = W.createWebEncoder(Helpers.loadMediaBunny, (blob, originalUri, opts) => {
  let onProgress = opts.onProgress
  let signal = opts.signal
  module_ => {
    let input = Bunny.createInput(module_, blob)
    {
      video: () => Bunny.primaryVideoTrack(input),
      requireVideo: video =>
        switch video {
        | Nullable.Value(video) if V.isTruthy(video) => video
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
        W.logger->W.debugDimensions(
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
        | Null.Value(codec) if V.isTruthy(codec) => codec
        | _ =>
          Bunny.dispose(input)
          JsExn.throw(JsError.make("No supported video codec available"))
        },
      audioCodec: (audio, codec) => Helpers.findEncodableAudioCodec(audio, codec.useWebM),
      conversion: (dimensions, audioTrack, codec, audioCodec) => {
        W.logger->W.debugCodecs(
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
        if V.isTruthy(audioTrack) && !V.isTruthy(audioCodec) {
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
                | Null.Value(info) if V.isTruthy(info) => Some({codec: info.codec})
                | _ => None
                },
              },
            ),
          configure: conversion => {
            switch onProgress {
            | Nullable.Value(callback) if V.isTruthy(callback) =>
              Bunny.setProgress(conversion, callback)
            | _ => ()
            }
            switch signal {
            | Nullable.Value(signal) if V.isTruthy(signal) =>
              Abort.addEventListener(
                signal,
                "abort",
                () => {
                  W.logger->W.debugMessage("compress: cancelled")
                  Bunny.cancel(conversion)->ignore
                },
                {once: true},
              )
            | _ => ()
            }
            W.logger->W.debugMessage("compress: starting conversion")
            let startTime = Bindings.Timer.performanceNow()
            {
              run: () => Bunny.execute(conversion),
              complete: () => {
                let elapsed = Bindings.Timer.performanceNow() - startTime
                let bytes = switch Bunny.buffer(target) {
                | Nullable.Value(bytes) if V.isTruthy(bytes) => bytes
                | _ =>
                  // A null buffer after successful execute is recoverable by the original fallback.
                  let err = JsError.make("Compression produced empty output")
                  W.logger->W.logErrorValue(err, dict{})
                  JsExn.throw(err)
                }
                let mimeType = codec.useWebM ? "video/webm" : "video/mp4"
                let savedBytes = Blob.blobSize(blob) - Int.toFloat(ArrayBuffer.byteLength(bytes))
                let savedPercent =
                  (savedBytes / Blob.blobSize(blob) * 100.)->Float.toFixed(~digits=1)
                W.logger->W.debugComplete(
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
                if Int.toFloat(ArrayBuffer.byteLength(bytes)) > W.maxSize {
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

let compressVideo = W.createWebCompressor((asset, options) => {
  let (onProgress, signal, onProbe) = switch options {
  | Nullable.Value(options) if V.isTruthy(options) => (
      options.onProgress,
      options.signal,
      options.onProbe,
    )
  | _ => (Nullable.undefined, Nullable.undefined, Nullable.undefined)
  }
  W.logger->W.debugStart(
    "compress: starting",
    {uri: Picker.uri(asset)->String.slice(~start=0, ~end=50), hasWebCodecs: W.hasWebCodecs()},
  )
  {
    // Prefer original File over re-fetching its possibly revoked blob URL.
    file: () => Picker.blobFile(asset),
    fetch: () => Bindings.Fetch.fetchUrl(Picker.uri(asset)),
    readBlob: response => Bindings.Fetch.blob(response),
    loaded: blob => {
      let isGif = Blob.blobType(blob) === "image/gif"
      let hasCodecs = W.hasWebCodecs()
      {
        shouldProbe: () => V.isTruthy(onProbe) && !isGif && hasCodecs,
        probe: () => Helpers.probeWithMediaBunny(blob),
        probed: metadata =>
          switch onProbe {
          | Nullable.Value(callback) => callback(metadata)
          | _ => ()
          },
        probeFailed: reason => W.logger->W.debugReason("video probe failed", {safeMessage: reason}),
        choose: () => {
          W.logger->W.debugFetched(
            "compress: fetched blob",
            {
              size: Blob.blobSize(blob),
              mimeType: Blob.blobType(blob),
              isGif,
              minSizeForCompression: Constants.\"COMPRESSION_MIN_SIZE_BYTES",
            },
          )
          if isGif {
            W.Skip({reason: #gif})
          } else if !hasCodecs {
            Skip({reason: #"no-webcodecs"})
          } else if Blob.blobSize(blob) < Constants.\"COMPRESSION_MIN_SIZE_BYTES" {
            Skip({reason: #"below-byte-threshold"})
          } else {
            Encode({
              run: () => doCompression(blob, Picker.uri(asset), {onProgress, signal}),
              failed: reason => {
                W.logger->W.warnReason(
                  "compress: MediaBunny compression failed, using original",
                  {safeMessage: reason},
                )
                #"compress-error-fallback"
              },
            })
          }
        },
        fallback: reason => {
          W.logger->W.debugSkip(
            "compress: skipping compression",
            {
              hasWebCodecs: hasCodecs,
              blobSize: Blob.blobSize(blob),
              minSize: Constants.\"COMPRESSION_MIN_SIZE_BYTES",
              reason,
            },
          )
          if Blob.blobSize(blob) > W.maxSize {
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
