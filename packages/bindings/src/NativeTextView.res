// The installed Bluesky native UITextView accepts these layout/selection fields
// and forwards the remaining native and web text props.
type props = {
  uiTextView: bool,
  selectable: option<bool>,
  numberOfLines: option<float>,
  style: dict<unknown>,
  dataSet: NativeView.dataSet,
  allowFontScaling: bool,
}

type renderProps = {...props, children: React.element}

@module("@bsky.app/react-native-uitextview")
external make: React.component<renderProps> = "UITextView"

module Legacy = {
  type props = {
    uiTextView: option<bool>,
    selectable: option<bool>,
    style: dict<unknown>,
    dataSet: option<NativeView.dataSet>,
  }

  type renderProps = {...props, children: React.element}

  @val @scope("Object")
  external textProps: (props, dict<unknown>) => props = "assign"

  @val @scope("Object")
  external renderProps: (@as(json`{}`) _, props, {children: React.element}) => renderProps =
    "assign"

  @module("@bsky.app/react-native-uitextview")
  external make: React.component<renderProps> = "UITextView"
}
