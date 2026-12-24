// This exact state stores app ImageMeta objects, never function-valued updates.
type image = Nullable.t<MediaImageTypes.imageMeta>
@module("react") external useImageState: unit => (image, image => unit) = "useState"

@module("./selectDialogImageNativeAction")
external selectImage: (
  [#avatar | #banner],
  Null.t<MediaImageTypes.imageMeta>,
  image => unit,
  Nullable.t<string> => unit,
  string => unit,
) => unit = "selectImage"
