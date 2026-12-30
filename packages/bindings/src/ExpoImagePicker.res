// Native picker returns an open asset object, whose original fields and spread
// order (including browser File, unknown fields and symbols) are preserved.
type asset = dict<unknown>
@get external mimeType: asset => Nullable.t<string> = "mimeType"
@get external uri: asset => string = "uri"
@get external file: asset => Nullable.t<ExpoFileSystem.browserFile> = "file"
// Caller must guard the optional file; this preserves an explicit second read.
@get external requiredFile: asset => ExpoFileSystem.browserFile = "file"
@get external fileSize: asset => Nullable.t<float> = "fileSize"
@get external requiredFileSize: asset => float = "fileSize"
@get external duration: asset => Nullable.t<float> = "duration"
@set external setDuration: (asset, float) => unit = "duration"

@get external width: asset => float = "width"
@get external height: asset => float = "height"
@get external nullableWidth: asset => Nullable.t<float> = "width"
@get external nullableHeight: asset => Nullable.t<float> = "height"
@get external requiredDuration: asset => float = "duration"
// A browser File is also a Blob; keep its original value for media reads.
@get external blobFile: asset => Nullable.t<BrowserMedia.blob> = "file"
@get external requiredBlobFile: asset => BrowserMedia.blob = "file"

type result
@get external canceled: result => bool = "canceled"
@get external requiredAssets: result => array<asset> = "assets"
@get external assets: result => Nullable.t<array<asset>> = "assets"
type preferredMode = [#automatic | #compatible | #current]
type videoExportPreset

@module("expo-image-picker") @scope("UIImagePickerPreferredAssetRepresentationMode")
external automaticMode: preferredMode = "Automatic"

@module("expo-image-picker") @scope("VideoExportPreset")
external passthroughPreset: videoExportPreset = "Passthrough"

type libraryOptions = {
  exif: bool,
  mediaTypes: array<[#images | #videos]>,
  quality: float,
  allowsMultipleSelection: bool,
  legacy: bool,
  base64: bool,
  selectionLimit: option<float>,
  shouldDownloadFromNetwork: bool,
  preferredAssetRepresentationMode: preferredMode,
  videoExportPreset: videoExportPreset,
  videoMaxDuration: float,
}

@module("expo-image-picker")
external launchImageLibrary: libraryOptions => promise<result> = "launchImageLibraryAsync"

// The public options object can contain additional fields and getters; the
// original native spread is preserved instead of rebuilding known properties.
@module("expo-image-picker")
external launchImageLibraryOpen: dict<unknown> => promise<result> = "launchImageLibraryAsync"

@module("expo-image-picker")
external launchCamera: dict<unknown> => promise<result> = "launchCameraAsync"

// A successful native picker result constructed by an app test fixture.
type successfulResult = {assets: array<asset>, canceled: bool}
external fromSuccess: successfulResult => result = "%identity"
