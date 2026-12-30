// The native manager accepts open React Native ViewProps and a native event.
@module("expo")
external requireNativeView: string => React.component<dict<unknown>> = "requireNativeView"

let nativeView = requireNativeView("EmojiPicker")
external nativeProps: EmojiPickerTypes.props => dict<unknown> = "%identity"

@react.componentWithProps
let make = ({onEmojiSelected} as props: EmojiPickerTypes.props) => {
  let onEmojiSelected = (event: EmojiPickerTypes.selectionEvent) =>
    onEmojiSelected(event.nativeEvent.emoji)
  React.jsx(
    nativeView,
    dict{
      ...nativeProps(props),
      "onEmojiSelected": Bindings.JsValue.toUnknown(onEmojiSelected),
    },
  )
}

let default = make
