type options = {maxDimension: float, maxBytes: float}
type compressedImage = {uri: string, width: float, height: float, size: float, quality: float}

@module("@bsky.app/expo-bluesky-image-compressor")
external compressImage: (string, options) => promise<compressedImage> = "compressImage"
