type options = {maxDimension: float, maxBytes: float}

type compressedImage = {
  uri: string,
  width: float,
  height: float,
  size: float,
  quality: float,
}

let compressImage: (string, options) => promise<compressedImage>
