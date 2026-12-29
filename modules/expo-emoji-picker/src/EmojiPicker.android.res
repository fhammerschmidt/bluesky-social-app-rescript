@module("react-native")
external useColorScheme: unit => Null.t<[#light | #dark]> = "useColorScheme"

@react.componentWithProps
let make = ({onEmojiSelected}: EmojiPickerTypes.props) => {
  let scheme = useColorScheme()
  let styles = React.useMemo1(() => Bindings.NativeStyle.Object(
    dict{
      "flex": Bindings.JsValue.toUnknown(1.),
      "width": Bindings.JsValue.toUnknown("100%"),
      "backgroundColor": Bindings.JsValue.toUnknown(
        scheme->Null.toOption === Some(#dark) ? "#000" : "#fff",
      ),
    },
  ), [scheme])
  <EmojiPickerView onEmojiSelected={emoji => onEmojiSelected(emoji)} style=styles />
}

let default = make
