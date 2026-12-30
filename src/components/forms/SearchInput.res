// The existing search field forwards open native props after composing its own typed input fields.
external forwardedInputProps: dict<unknown> => TextField.inputProps = "%identity"

module Ui = RescriptUi
module Style = NativeStyle

type props = SearchInputUi.props

@react.componentWithProps
let make = ({?value, ?label, ?onClearText, ?hotkey, ref: ?inputRef} as props: props) => {
  let ref = inputRef->Option.getOr(ReactRef.Undefined)
  // Foreign native input extras, including enumerable symbols, still pass through.
  let rest = props->JsObject.omitOwnEnumerable(["value", "label", "onClearText", "hotkey", "ref"])
  let theme = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let showClear = value->Option.mapOr(false, value => value->String.length > 0)
  let internalRef = React.useRef(Nullable.null)

  React.useEffect1(() =>
    if hotkey->Option.getOr(false) {
      Some(
        SearchInputUi.listenFocusSearch(() =>
          switch internalRef.current {
          | Nullable.Value(target) => target->NativeTextInput.focus
          | _ => ()
          }
        ),
      )
    } else {
      None
    }
  , [hotkey])

  <NativeView style={Style.Array([Ui.wFull, Ui.relative])}>
    <TextField.RootComponent>
      <TextField.IconComponent
        icon={SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded"}
      />
      <TextField.InputView
        {...forwardedInputProps(
          dict{
            // Defer mergeRefs until the actual callback, matching React Compiler's
            // original ref-handling boundary and cleanup return.
            "inputRef": JsValue.toUnknown(node =>
              ReactRefInterop.mergeRefs([ReactRef.Object(internalRef), ref])(node)
            ),
            "label": JsValue.toUnknown(
              switch label {
              | Some(label) if label !== "" => label
              | _ => l(Lingui.msg({message: "Search"}))
              },
            ),
            "value": JsValue.toUnknown(value),
            "placeholder": JsValue.toUnknown(l(Lingui.msg({message: "Search"}))),
            "returnKeyType": JsValue.toUnknown("search"),
            "keyboardAppearance": JsValue.toUnknown(theme.scheme),
            "selectTextOnFocus": JsValue.toUnknown(AppEnv.isNative),
            "autoFocus": JsValue.toUnknown(false),
            "accessibilityRole": JsValue.toUnknown("search"),
            "autoCorrect": JsValue.toUnknown(false),
            "autoComplete": JsValue.toUnknown("off"),
            "autoCapitalize": JsValue.toUnknown("none"),
            "style": JsValue.toUnknown(
              Style.Array([
                Style.Object(showClear ? dict{"paddingRight": JsValue.toUnknown(24)} : dict{}),
              ]),
            ),
            ...rest,
          },
        )}
      />
    </TextField.RootComponent>
    {showClear
      ? <NativeView
          style={Style.Array([
            Ui.absolute,
            Ui.z20,
            SearchInputUi.myAuto,
            SearchInputUi.inset0,
            Ui.justifyCenter,
            Ui.prSm,
            Style.Object(dict{"left": JsValue.toUnknown("auto")}),
          ])}
        >
          <SearchInputUi.ClearButton
            testID="searchTextInputClearBtn"
            onPress=onClearText
            label={l(Lingui.msg({message: "Clear search query"}))}
            hitSlop=Ui.hitSlop10
            size=#tiny
            shape=#round
            variant=#ghost
            color=#secondary
          >
            <SearchInputUi.ClearIcon
              icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#xs
            />
          </SearchInputUi.ClearButton>
        </NativeView>
      : React.null}
  </NativeView>
}

let \"SearchInput" = make
