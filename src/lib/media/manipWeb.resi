type downloadOptions = {uri: string, maxDimension: float, maxSize: float, timeout: float}

let compressIfNeeded: (
  MediaImageTypes.pickerImage,
  MediaImageTypes.compressionOptions,
) => promise<MediaImageTypes.pickerImage>

let downloadAndResize: downloadOptions => promise<MediaImageTypes.pickerImage>
let shareImageModal: {"uri": string} => promise<unit>
let saveImageToMediaLibrary: {"uri": string} => promise<unit>
let getImageDim: string => promise<MediaUtil.dimensions>
let saveBytesToDisk: (string, Uint8Array.t, string) => promise<bool>
let safeDelete: unit => unit
