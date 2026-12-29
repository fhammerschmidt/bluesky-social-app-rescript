type initialImage = MediaImageTypes.initialImage

let compressImage: (
  MediaImageTypes.composerImage,
  MediaImageTypes.compressionOptions,
) => promise<MediaImageTypes.pickerImage>

let createComposerImage: MediaImageTypes.imageInput => promise<MediaImageTypes.composerImage>
let createInitialImages: option<array<initialImage>> => array<MediaImageTypes.composerImage>
let pasteImage: string => promise<MediaImageTypes.composerImage>
let cropImage: MediaImageTypes.composerImage => promise<MediaImageTypes.composerImage>

let manipulateImage: (
  MediaImageTypes.composerImage,
  MediaImageTypes.transformation,
) => promise<MediaImageTypes.composerImage>

let resetImageManipulation: MediaImageTypes.composerImage => MediaImageTypes.composerImage
let purgeTemporaryImageFiles: unit => unit
