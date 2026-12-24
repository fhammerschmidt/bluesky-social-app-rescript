let loadMediaBunny: unit => promise<Bindings.MediaBunny.module_>
type videoCodecInfo = {codec: Bindings.MediaBunny.videoCodec, useWebM: bool}
type audioCodecInfo = {codec: Bindings.MediaBunny.audioEncodeCodec}
type dimensions = {width: float, height: float}
let probeWithMediaBunny: Bindings.BrowserMedia.blob => promise<VideoTelemetry.metadata>
let findEncodableVideoCodec: (float, float) => promise<Null.t<videoCodecInfo>>

let findEncodableAudioCodec: (
  Nullable.t<Bindings.MediaBunny.audioTrack>,
  bool,
) => promise<Null.t<audioCodecInfo>>

let calculateDimensions: (float, float, float) => dimensions
