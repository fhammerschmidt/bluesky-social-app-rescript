module Style = NativeStyle
module Browser = BrowserMedia
module View = NativeView
module Ui = RescriptUi
module Field = AdvancedSearchFieldUi
module Auto = AdvancedSearchAutocompleteUi
module Shared = AutocompleteInputShared

type props = Field.textProps

let renderItem = props => React.jsx(Autocomplete.\"AutocompleteItemProfile", props)

// Web: shared floating autocomplete popover.
let \"AutocompleteInput" = React.component((props: props) => {
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let (focused, setFocused) = ReactState.useBoolState(false)
  let (dismissedByScroll, setDismissedByScroll) = ReactState.useBoolState(false)
  let sift = Sift.useSift({
    offset: Auto.pXs->Auto.padding,
    placement: #"bottom-start",
    dynamicWidth: true,
  })
  let lastToken = Shared.lastTokenOf(props.value)
  let {items} = AutocompleteQuery.useAutocomplete({kind: #profile, query: lastToken})
  let showDropdown =
    focused && !dismissedByScroll && lastToken->String.length > 0 && items->Array.length > 0

  React.useEffect1(() => {
    if !showDropdown {
      None
    } else {
      let onScroll = () => setDismissedByScroll(true)
      // Capture scrolls inside the dialog too.
      Browser.addWindowListener("scroll", onScroll, true)
      Some(() => Browser.removeWindowListener("scroll", onScroll, true))
    }
  }, [showDropdown])

  let targetProps = sift->Sift.targetProps
  let anchorRef = targetProps->JsObject.getOwnValue(JsObject.String("ref"))
  let comboboxProps = targetProps->JsObject.omitOwnEnumerable(["ref"])
  <View style={Style.Array([Ui.relative])}>
    <Field.TextRoot>
      {React.jsx(
        Field.rawInput,
        dict{
          ...comboboxProps,
          "inputRef": anchorRef,
          "label": JsValue.toUnknown(props.label),
          "value": JsValue.toUnknown(props.value),
          "placeholder": JsValue.toUnknown(props.placeholder),
          "keyboardAppearance": JsValue.toUnknown(t.scheme),
          "autoCorrect": JsValue.toUnknown(false),
          "autoComplete": JsValue.toUnknown("off"),
          "autoCapitalize": JsValue.toUnknown("none"),
          "style": JsValue.toUnknown(Style.Array([Field.pr2xl])),
          "onChangeText": JsValue.toUnknown(text => {
            setDismissedByScroll(false)
            props.onChangeText(text)
          }),
          "onFocus": JsValue.toUnknown(() => {
            setDismissedByScroll(false)
            setFocused(true)
          }),
          "onBlur": JsValue.toUnknown(() => setFocused(false)),
          "onSubmitEditing": JsValue.toUnknown(props.onSubmitEditing),
        },
      )}
    </Field.TextRoot>
    {props.value->String.length > 0
      ? Field.clearButton(
          ~label=l(Lingui.msg({message: "Clear"})),
          ~onClear=() => props.onChangeText(""),
          ~right=8,
        )
      : React.null}
    {showDropdown
      ? <Autocomplete
          sift
          data=items
          render=renderItem
          onSelect={item =>
            switch Shared.appendSelection(props.value, lastToken, item) {
            | Null.Value(next) => props.onChangeText(next)
            | Null => ()
            }}
          onDismiss={() => ()}
        />
      : React.null}
  </View>
})
