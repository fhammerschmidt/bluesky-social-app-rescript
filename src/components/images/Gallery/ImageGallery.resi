type viewContext = [#ThreadHighlighted | #Feed | #ChatMessage]

type props = {
  images: array<Post.viewImage>,
  onPress?: LightboxTypes.imagePress,
  onPressIn?: int => unit,
  viewContext: option<viewContext>,
  isWithinQuote: option<bool>,
  metricsPostContext: option<LightboxTypes.postContext>,
}

type bleedProps = {children: React.element}
type bleedContext = {bleedRef: React.ref<Null.t<Bindings.NativeView.node>>}
let \"GalleryBleed": React.component<bleedProps>
let useGalleryBleed: unit => bleedContext
let \"MIN_ASPECT_RATIO": float
let \"MAX_ASPECT_RATIO": float
let \"Gallery": React.component<props>
let make: React.component<props>
