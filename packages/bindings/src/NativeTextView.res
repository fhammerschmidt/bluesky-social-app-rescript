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
