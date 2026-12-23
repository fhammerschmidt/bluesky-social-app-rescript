type image = MediaImageTypes.composerImage
type meta = MediaImageTypes.imageMeta

@get external transformed: image => Nullable.t<meta> = "transformed"
@get external source: image => meta = "source"

// Cap decoded-memory pressure across all callers.
let limit = Limit.createLimit(2.)

let compressImage = (image, opts) =>
  limit(() =>
    CompressToFit.compressToFit(
      switch image->transformed {
      | Nullable.Value(meta) if Bindings.JsValue.isTruthy(meta) => meta
      | _ => image->source
      },
      opts,
    )
  )
