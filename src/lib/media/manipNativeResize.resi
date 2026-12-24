type downloadOptions = {uri: string, maxDimension: float, maxSize: float, timeout: float}

let compressIfNeeded: (
  MediaImageTypes.pickerImage,
  MediaImageTypes.compressionOptions,
) => promise<MediaImageTypes.pickerImage>

let downloadAndResize: downloadOptions => promise<option<MediaImageTypes.pickerImage>>
let downloadImage: (string, string, float) => promise<string>
