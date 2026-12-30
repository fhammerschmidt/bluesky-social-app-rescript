// This exact state stores app ImageMeta objects, never function-valued updates.
type image = Nullable.t<MediaImageTypes.imageMeta>
@module("react") external useImageState: unit => (image, image => unit) = "useState"

@module("#/lib/strings/errors")
external cleanError: JsPromise.reason => string = "cleanError"

let selectImage = (kind, img: Null.t<MediaImageTypes.imageMeta>, setNew, setUrl, setError) => {
  setError("")
  if img == Null.null || (kind == #banner && !JsValue.isTruthy(img)) {
    setNew(Nullable.null)
    setUrl(Nullable.null)
  } else {
    NativeControl.tryCatchSync(
      () => {
        let image = Null.getUnsafe(img)
        setNew(Nullable.make(image))
        setUrl(Nullable.make(image.path))
      },
      reason => setError(cleanError(reason)),
    )
  }
}
