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
