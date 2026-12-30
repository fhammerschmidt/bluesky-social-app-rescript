type options = {maxDimension: float, maxBytes: float}

type compressedImage = {
  // file:// JPEG in the app cache.
  uri: string,
  width: float,
  height: float,
  size: float,
  quality: float,
}

type nativeModule

@module("expo-modules-core")
external requireNativeModule: string => nativeModule = "requireNativeModule"

@send
external compressAsync: (nativeModule, string, options) => promise<compressedImage> =
  "compressAsync"

let nativeModule = requireNativeModule("ExpoBlueskyImageCompressor")

// Re-encode as JPEG, limiting long-side dimensions and size without decoding
// repeatedly. The native implementation also accepts base64 and Android content URIs.
let compressImage = (uri, options) => nativeModule->compressAsync(uri, options)
