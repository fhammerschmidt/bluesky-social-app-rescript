type downloadOptions = MediaImageTypes.downloadOptions

let compressIfNeeded: (
  MediaImageTypes.pickerImage,
  MediaImageTypes.compressionOptions,
) => promise<MediaImageTypes.pickerImage>

let downloadAndResize: downloadOptions => promise<option<MediaImageTypes.pickerImage>>
let shareImageModal: {"uri": string} => promise<unit>
let saveImageToMediaLibrary: {"uri": string} => promise<unit>
let getImageDim: string => promise<MediaUtil.dimensions>
let saveBytesToDisk: (string, Uint8Array.t, string) => promise<bool>
let safeDelete: string => unit
