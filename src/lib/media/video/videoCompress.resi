type options = MediaVideoTypes.compressionOptions

let compressVideo: (
  Bindings.ExpoImagePicker.asset,
  Nullable.t<options>,
) => promise<MediaVideoTypes.compressedVideo>
