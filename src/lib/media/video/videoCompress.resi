type options = MediaVideoTypes.compressionOptions

let compressVideo: (
  ExpoImagePicker.asset,
  Nullable.t<options>,
) => promise<MediaVideoTypes.compressedVideo>
