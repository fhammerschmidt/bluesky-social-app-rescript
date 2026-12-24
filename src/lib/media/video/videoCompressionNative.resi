type options = {
  onProgress: Nullable.t<float => unit>,
  signal: Nullable.t<Bindings.Abort.signal>,
  onProbe: Nullable.t<VideoTelemetry.metadata => unit>,
}

let compressVideo: (
  Bindings.ExpoImagePicker.asset,
  Nullable.t<options>,
) => promise<MediaVideoTypes.compressedVideo>
