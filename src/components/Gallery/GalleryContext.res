type context = {
  label: string,
  itemKeys: array<string>,
  activeIndex: float,
  endIndex: float,
  revealIndex: float => unit,
}

let \"GalleryContext": React.Context.t<Null.t<context>> = React.createContext(Null.null)
ReactState.setContextDisplayName(\"GalleryContext", "GalleryContext")

let useGalleryContext = () =>
  switch React.useContext(\"GalleryContext") {
  | Null.Value(context) if JsValue.isTruthy(context) => context
  | _ => JsError.throwWithMessage("useGalleryContext must be used within Gallery.Root")
  }
