// The existing search field forwards open native props after composing its own typed input fields.
external forwardedInputProps: dict<unknown> => TextField.inputProps = "%identity"

module U = SearchInputUi
module Ui = RescriptUi
module Style = NativeStyle
module V = JsValue
module O = JsObject
module Ref = ReactRef
module View = NativeView
module Input = NativeTextInput
module Lingui = Bindings.Lingui

// SearchInput intentionally forwards the complete open TextField props.
type props = U.props

let \"SearchInput" = React.component((props: props) => {
  let value = props->U.value
  let label = props->U.label
  let onClearText = props->U.onClearText
  let hotkey = props->U.hotkey
  let ref = props->U.inputRef
  let rest = props->O.omitOwnEnumerable(["value", "label", "onClearText", "hotkey", "ref"])
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let showClear = switch value {
  | Nullable.Value(value) => value->String.length > 0
  | _ => false
  }
  let internalRef = React.useRef(Nullable.null)

  React.useEffect1(() =>
    if hotkey->Option.getOr(false) {
      Some(
        U.listenFocusSearch(
          () =>
            switch internalRef.current {
            | Nullable.Value(target) => target->Input.focus
            | _ => ()
            },
        ),
      )
    } else {
      None
    }
  , [hotkey])

  <View style={Style.Array([Ui.wFull, Ui.relative])}>
    <U.Root>
      <U.Icon icon={SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded"} />
      {React.jsx(
        TextField.\"Input",
        forwardedInputProps(
          dict{
            // Defer mergeRefs until the actual callback, matching React Compiler's
            // original ref-handling boundary and cleanup return.
            "inputRef": V.toUnknown(node =>
              ReactRefInterop.mergeRefs([Ref.Object(internalRef), ref])(node)
            ),
            "label": V.toUnknown(
              switch label {
              | Nullable.Value(label) if label !== "" => label
              | _ => l(Lingui.msg({message: "Search"}))
              },
            ),
            "value": V.toUnknown(value),
            "placeholder": V.toUnknown(l(Lingui.msg({message: "Search"}))),
            "returnKeyType": V.toUnknown("search"),
            "keyboardAppearance": V.toUnknown(t.scheme),
            "selectTextOnFocus": V.toUnknown(AppEnv.isNative),
            "autoFocus": V.toUnknown(false),
            "accessibilityRole": V.toUnknown("search"),
            "autoCorrect": V.toUnknown(false),
            "autoComplete": V.toUnknown("off"),
            "autoCapitalize": V.toUnknown("none"),
            "style": V.toUnknown(
              Style.Array([
                Style.Object(showClear ? dict{"paddingRight": V.toUnknown(24)} : dict{}),
              ]),
            ),
            ...rest,
          },
        ),
      )}
    </U.Root>
    {showClear
      ? <View
          style={Style.Array([
            Ui.absolute,
            Ui.z20,
            U.myAuto,
            U.inset0,
            Ui.justifyCenter,
            Ui.prSm,
            Style.Object(dict{"left": V.toUnknown("auto")}),
          ])}
        >
          <U.ClearButton
            testID="searchTextInputClearBtn"
            onPress=onClearText
            label={l(Lingui.msg({message: "Clear search query"}))}
            hitSlop=Ui.hitSlop10
            size=#tiny
            shape=#round
            variant=#ghost
            color=#secondary
          >
            <U.ClearIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#xs />
          </U.ClearButton>
        </View>
      : React.null}
  </View>
})

// The Sift hook returns a closed combobox target contract. This direct typed
// view forwards those native fields without another component or dictionary.
module SiftAnchor = {
  type props = {
    ...Sift.inputTarget,
    hotkey: bool,
    value: string,
    onFocus: unit => unit,
    onBlur: unit => unit,
    onChangeText: string => unit,
    onClearText: unit => unit,
    onSubmitEditing: unit => unit,
  }

  @module("#/components/forms/SearchInput") external make: React.component<props> = "SearchInput"
}
