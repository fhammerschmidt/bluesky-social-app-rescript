type imageGeometry = {path: string, width: float, height: float}
type imageMeta = {...imageGeometry, mime: string}
// Expo picker assets may supply an absent MIME type. Keep that raw value in
// the original source; manipulated/compressed outputs always have a MIME.
type imageInput = {...imageGeometry, mime: Nullable.t<string>}
type imageSource = {id: string, ...imageInput}
type transformation = {crop?: ExpoImageManipulator.cropArea}

type composerImage = {
  alt: string,
  source: imageSource,
  localRefPath?: string,
  transformed?: imageMeta,
  manips?: transformation,
}

type compressionOptions = {maxDimension: float, maxSize: float}
type pickerImage = {path: string, width: float, height: float, mime: string, size: float}

// An existing picker image has a non-null MIME string, a valid raw nullable
// input. Preserve the full JS object; record coercion cannot widen this field.
external pickerInput: pickerImage => imageInput = "%identity"

// Foreign options may have accessors; preserve eager JS destructuring order.
@get external maxDimension: compressionOptions => float = "maxDimension"
@get external maxSize: compressionOptions => float = "maxSize"

@get external source: composerImage => imageSource = "source"
@get external transformed: composerImage => Nullable.t<imageMeta> = "transformed"
@get external alt: composerImage => Nullable.t<string> = "alt"
@get external localRefPath: composerImage => Nullable.t<string> = "localRefPath"

type downloadOptions = {uri: string, maxDimension: float, maxSize: float, timeout: float}

let displayGeometry = (image: composerImage): imageGeometry =>
  switch image.transformed {
  | Some(meta) if JsValue.isTruthy(meta) => (meta :> imageGeometry)
  | _ => (image.source :> imageGeometry)
  }

type initialImage = {uri: string, width: float, height: float, altText?: string}
