module Ui = RescriptUi
module Style = Bindings.NativeStyle
module U = DmProfilePickerUi
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui

type props = {
  value: string,
  onChangeText: string => unit,
  onEscape: unit => unit,
  inputRef: U.inputRef,
}

let \"UserSearchInput" = ({value, onChangeText, onEscape, inputRef}: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let {
    state: hovered,
    onIn: onMouseEnter,
    onOut: onMouseLeave,
  } = UseInteractionState.useInteractionState()
  let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
  let interacted = hovered || focused
  React.jsxs(
    Bindings.NativeView.raw,
    dict{
      ...GroupChatJoinUi.webProps(
        dict{
          "onMouseEnter": JsValue.toUnknown(onMouseEnter),
          "onMouseLeave": JsValue.toUnknown(onMouseLeave),
        },
      ),
      "style": JsValue.toUnknown(Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])),
      "children": JsValue.toUnknown(
        React.array([
          React.jsx(
            SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded",
            dict{
              "size": JsValue.toUnknown("md"),
              "fill": JsValue.toUnknown(
                interacted ? t.palette.primary_500 : t.palette->U.contrast300,
              ),
            },
          ),
          <U.Input
            ref=inputRef
            placeholder={l(Lingui.msg({message: "Search for people"}))}
            value
            onChangeText
            onFocus
            onBlur
            style={Style.Array([
              Ui.flex1,
              DmRequestListUi.pyMd,
              Ui.textMd,
              Style.Object(t.atoms.text),
            ])}
            placeholderTextColor={t.palette->U.contrast500}
            keyboardAppearance={t->U.themeName == "light" ? #light : #dark}
            returnKeyType=#search
            clearButtonMode=#"while-editing"
            maxLength=50.
            onKeyPress={e => {
              if e.nativeEvent["key"] == "Escape" {
                onEscape()
              }
            }}
            autoCorrect=false
            autoComplete=#off
            autoCapitalize=#none
            autoFocus=true
            accessibilityLabel={l(Lingui.msg({message: "Search profiles"}))}
            accessibilityHint={l(Lingui.msg({message: "Searches for profiles"}))}
          />,
        ]),
      ),
    },
  )
}

let \"UserSearchInput" = React.component(\"UserSearchInput")
