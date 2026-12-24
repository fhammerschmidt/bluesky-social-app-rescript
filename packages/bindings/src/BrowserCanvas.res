module Blob = BrowserMedia
@instanceOf("ImageBitmap") type bitmap
@instanceOf("HTMLCanvasElement") type canvas
@instanceOf("HTMLImageElement") type image
type context
@unboxed type drawSource = Canvas(canvas) | Bitmap(bitmap) | Image(image)

type bitmapOptions = {imageOrientation: [#"from-image"]}
@val external decodeBitmap: (Blob.blob, bitmapOptions) => promise<bitmap> = "createImageBitmap"
@val external canvasBitmap: canvas => promise<bitmap> = "createImageBitmap"
@get external bitmapWidth: bitmap => float = "width"
@get external bitmapHeight: bitmap => float = "height"
@send external closeBitmap: bitmap => unit = "close"
@new external makeImage: unit => image = "Image"
@set external setImageSrc: (image, string) => unit = "src"
@send external decodeImage: image => promise<unit> = "decode"
@get external naturalWidth: image => float = "naturalWidth"
@get external naturalHeight: image => float = "naturalHeight"
@val @scope("document") external createElement: [#canvas] => canvas = "createElement"

@send @return(nullable)
external getContext: (canvas, [#"2d"]) => option<context> = "getContext"

@get external width: canvas => float = "width"
@get external height: canvas => float = "height"
@set external setWidth: (canvas, float) => unit = "width"
@set external setHeight: (canvas, float) => unit = "height"
@set external setSmoothingQuality: (context, [#high]) => unit = "imageSmoothingQuality"
@set external setFillStyle: (context, string) => unit = "fillStyle"
@send external fillRect: (context, float, float, float, float) => unit = "fillRect"
@send external drawImage: (context, drawSource, float, float, float, float) => unit = "drawImage"
@send external toBlob: (canvas, Nullable.t<Blob.blob> => unit, string, float) => unit = "toBlob"
@val @scope("URL") external createObjectURL: Blob.blob => string = "createObjectURL"
@val @scope("URL") external revokeObjectURL: string => unit = "revokeObjectURL"

@get external imageWidth: image => float = "width"
@get external imageHeight: image => float = "height"
@set external setImageOnLoad: (image, unit => unit) => unit = "onload"
@send external drawImageAt: (context, drawSource, float, float) => unit = "drawImage"
@send external toDataURL: (canvas, string) => string = "toDataURL"
@send external toBlobDefault: (canvas, Nullable.t<Blob.blob> => unit) => unit = "toBlob"

// The legacy browser resize path uses an actual document-created image and
// event callbacks rather than image.decode(). Preserve that scheduling.
@val @scope("document") external createImageElement: [#img] => image = "createElement"
@set external setImageLoadValue: (image, unknown => unit) => unit = "onload"
@set external setImageErrorValue: (image, unknown => unit) => unit = "onerror"
type imageErrorEvent
@get external imageError: imageErrorEvent => unknown = "error"
@send external addImageLoadListener: (image, [#load], unit => unit) => unit = "addEventListener"

@send
external addImageErrorListener: (image, [#error], imageErrorEvent => unit) => unit =
  "addEventListener"

@send external toDataURLQuality: (canvas, string, float) => string = "toDataURL"
