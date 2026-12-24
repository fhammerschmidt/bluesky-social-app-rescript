module Bunny = Bindings.MediaBunny
module Blob = Bindings.BrowserMedia

@module("./mediabunny") external loadMediaBunny: unit => promise<Bunny.module_> = "loadMediaBunny"

type metrics = (Nullable.t<string>, float, float, float, bool, Bunny.packetStats, float)

type probePlan = {
  video: unit => promise<Nullable.t<Bunny.videoTrack>>,
  requireVideo: Nullable.t<Bunny.videoTrack> => Bunny.videoTrack,
  audio: unit => promise<Nullable.t<Bunny.audioTrack>>,
  stats: Bunny.videoTrack => promise<metrics>,
  complete: (Nullable.t<Bunny.audioTrack>, metrics) => VideoTelemetry.metadata,
  dispose: unit => unit,
}

@module("./videoCompressionWebProbeNative")
external createMediaProbe: (
  unit => promise<Bunny.module_>,
  (Bunny.module_, Blob.blob) => probePlan,
) => Blob.blob => promise<VideoTelemetry.metadata> = "createMediaProbe"

let probeWithMediaBunny = createMediaProbe(loadMediaBunny, (module_, blob) => {
  let input = Bunny.createInput(module_, blob)
  {
    video: () => Bunny.primaryVideoTrack(input),
    requireVideo: video =>
      switch video {
      | Nullable.Value(video) if Bindings.JsValue.isTruthy(video) => video
      | _ => JsExn.throw(JsError.make("No video track found"))
      },
    audio: () => Bunny.primaryAudioTrack(input),
    stats: video =>
      Bindings.JsPromise.all7((
        Bunny.codec(video),
        Bunny.codedWidth(video),
        Bunny.codedHeight(video),
        Bunny.rotation(video),
        Bunny.hasHighDynamicRange(video),
        // Fixed packet sample, not the whole input, for approximate metadata.
        Bunny.computePacketStats(video, 100.),
        Bunny.computeDuration(input),
      )),
    complete: (audio, (codec, width, height, rotation, isHDR, stats, duration)) => {
      let mimeType = Blob.blobType(blob)
      {
        mimeType: Bindings.JsValue.isTruthy(mimeType) ? mimeType : "video/mp4",
        codec: codec->Nullable.toOption->Option.getOr("unknown"),
        width,
        height,
        duration,
        bitrate: Math.round(stats.averageBitrate),
        fileSize: Blob.blobSize(blob),
        hasAudio: audio !== Nullable.null,
        frameRate: stats.averagePacketRate,
        rotation,
        isHDR,
      }
    },
    dispose: () => Bunny.dispose(input),
  }
})

// H.264/HEVC prefer MP4; VP9/VP8 are WebM fallbacks.
let videoCodecs: array<Bunny.videoCodec> = [#avc, #hevc, #vp9, #vp8]
let audioCodecsMp4: array<Bunny.audioEncodeCodec> = [#aac]
let audioCodecsWebM: array<Bunny.audioEncodeCodec> = [#opus, #vorbis]

type logger
type codecDetails = {codec: Bunny.videoCodec, canEncode: bool, width: float, height: float}

type audioSourceDetails = {
  sourceCodec: Nullable.t<string>,
  canDecode: bool,
  channels: float,
  sampleRate: float,
}

type audioEncodeDetails = {codec: Bunny.audioEncodeCodec, canEncode: bool}
@module("#/logger") external logger: logger = "logger"
@send external debugVideoCodec: (logger, string, codecDetails) => unit = "debug"
@send external debugAudioSource: (logger, string, audioSourceDetails) => unit = "debug"
@send external debugAudioCodec: (logger, string, audioEncodeDetails) => unit = "debug"

type videoCodecInfo = {codec: Bunny.videoCodec, useWebM: bool}
type audioCodecInfo = {codec: Bunny.audioEncodeCodec}
type dimensions = {width: float, height: float}

let findEncodableVideoCodec = async (width, height) => {
  let module_ = await loadMediaBunny()
  let canEncodeVideo = Bunny.videoEncoder(module_)
  let result = ref(Null.null)
  let index = ref(0)
  while index.contents < Array.length(videoCodecs) && result.contents === Null.null {
    let codec = Array.getUnsafe(videoCodecs, index.contents)
    let canEncode = await canEncodeVideo(
      codec,
      {width, height, bitrate: VideoCompressionConstants.\"COMPRESSION_TARGET_BITRATE"},
    )
    logger->debugVideoCodec("compress: checking video codec", {codec, canEncode, width, height})
    if canEncode {
      result := Null.make({codec, useWebM: codec === #vp8 || codec === #vp9})
    }
    index := index.contents + 1
  }
  result.contents
}

let findEncodableAudioCodec = async (audioTrack, useWebM) => {
  let module_ = await loadMediaBunny()
  let canEncodeAudio = Bunny.audioEncoder(module_)
  switch audioTrack {
  | Nullable.Value(audioTrack) if Bindings.JsValue.isTruthy(audioTrack) =>
    let canDecode = await Bunny.canDecode(audioTrack)
    logger->debugAudioSource(
      "compress: checking audio source",
      {
        sourceCodec: Bunny.audioCodec(audioTrack),
        canDecode,
        channels: Bunny.numberOfChannels(audioTrack),
        sampleRate: Bunny.sampleRate(audioTrack),
      },
    )
    if !canDecode {
      Null.null
    } else {
      let codecs = useWebM ? audioCodecsWebM : audioCodecsMp4
      let result = ref(Null.null)
      let index = ref(0)
      while index.contents < Array.length(codecs) && result.contents === Null.null {
        let codec = Array.getUnsafe(codecs, index.contents)
        let canEncode = await canEncodeAudio(
          codec,
          {
            numberOfChannels: Bunny.numberOfChannels(audioTrack),
            sampleRate: Bunny.sampleRate(audioTrack),
          },
        )
        logger->debugAudioCodec("compress: checking audio encode codec", {codec, canEncode})
        if canEncode {
          result := Null.make({codec: codec})
        }
        index := index.contents + 1
      }
      result.contents
    }
  | _ => Null.null
  }
}

let calculateDimensions = (width, height, maxDimension) => {
  let maxSide = Math.max(width, height)
  if maxSide <= maxDimension {
    {width, height}
  } else {
    let scale = maxDimension / maxSide
    {width: Math.round(width * scale), height: Math.round(height * scale)}
  }
}
