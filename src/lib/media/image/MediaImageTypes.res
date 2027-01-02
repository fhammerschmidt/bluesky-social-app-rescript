// The app forwards open image records to its gallery and compressor.
type composerImage = dict<unknown>
type imageMeta = {path: string, width: float, height: float, mime: string}
type compressionOptions = {maxDimension: float, maxSize: float}
type pickerImage = {path: string, width: float, height: float, mime: string, size: float}

// Foreign options may have accessors; preserve eager JS destructuring order.
@get external maxDimension: compressionOptions => float = "maxDimension"
@get external maxSize: compressionOptions => float = "maxSize"

@get external source: composerImage => imageMeta = "source"
@get external transformed: composerImage => Nullable.t<imageMeta> = "transformed"
@get external alt: composerImage => Nullable.t<string> = "alt"
@get external localRefPath: composerImage => Nullable.t<string> = "localRefPath"

type downloadOptions = {uri: string, maxDimension: float, maxSize: float, timeout: float}
