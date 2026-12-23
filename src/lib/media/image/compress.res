type image = MediaImageTypes.composerImage
type meta = MediaImageTypes.imageMeta
type options = MediaImageTypes.compressionOptions
type pickerImage = MediaImageTypes.pickerImage

@get external transformed: image => Nullable.t<meta> = "transformed"
@get external source: image => meta = "source"

@module("./compressToFit")
external compressToFit: (meta, options) => promise<pickerImage> = "compressToFit"

// Cap decoded-memory pressure across all callers.
let limit = Limit.createLimit(2.)

let compressImage = (image, opts) =>
  limit(() =>
    compressToFit(
      switch image->transformed {
      | Nullable.Value(meta) if Bindings.JsValue.isTruthy(meta) => meta
      | _ => image->source
      },
      opts,
    )
  )
