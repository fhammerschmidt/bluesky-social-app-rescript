let loadMediaBunny: unit => promise<MediaBunny.module_>
type videoCodecInfo = {codec: MediaBunny.videoCodec, useWebM: bool}
type audioCodecInfo = {codec: MediaBunny.audioEncodeCodec}
type dimensions = {width: float, height: float}
let probeWithMediaBunny: BrowserMedia.blob => promise<VideoTelemetry.metadata>
let findEncodableVideoCodec: (float, float) => promise<Null.t<videoCodecInfo>>

let findEncodableAudioCodec: (
  Nullable.t<MediaBunny.audioTrack>,
  bool,
) => promise<Null.t<audioCodecInfo>>

let calculateDimensions: (float, float, float) => dimensions
