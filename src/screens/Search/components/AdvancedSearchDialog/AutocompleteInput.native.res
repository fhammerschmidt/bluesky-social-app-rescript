module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
module Ui = RescriptUi
module Field = AdvancedSearchFieldUi
module Auto = AdvancedSearchAutocompleteUi
module Shared = AutocompleteInputShared
module Pressable = Bindings.NativePressable.DynamicAction

type props = Field.textProps

module OverlayList = {
  @react.component
  let make = (~items, ~onSelect) => {
    let t = Ui.useTheme()
    switch Auto.useModerationOpts() {
    | None => React.null
    | Some(moderationOpts) =>
      // Reversed above the input to keep the best match closest to it.
      let ordered = items->Array.copy
      ordered->Array.reverse
      <View
        style={Style.Array([
          Ui.absolute,
          Ui.z10,
          Auto.mbXs,
          Style.Object(
            dict{
              "left": JsValue.toUnknown(0),
              "right": JsValue.toUnknown(0),
              "bottom": JsValue.toUnknown("100%"),
            },
          ),
          Ui.border,
          Auto.roundedSm,
          Ui.overflowHidden,
          Style.Object(t.atoms.border_contrast_low),
          Style.Object(t.atoms.bg),
        ])}
      >
        {ordered
        ->Array.mapWithIndex((item, index) =>
          switch item {
          | AutocompleteItemTypes.Profile({key, profile}) =>
            <Pressable
              key
              accessibilityRole=#button
              onPress={() => onSelect(item)}
              style={state => Style.Array([
                Ui.pySm,
                Ui.pxMd,
                index !== 0 ? Auto.borderT : Style.False,
                Style.Object(t.atoms.border_contrast_low),
                state.pressed ? Style.Object(t.atoms.bg_contrast_25) : Style.False,
              ])}
            >
              <Auto.Header>
                <Auto.Avatar disabledPreview=true profile moderationOpts />
                <Auto.NameAndHandle profile moderationOpts />
              </Auto.Header>
            </Pressable>
          | _ => React.null
          }
        )
        ->React.array}
      </View>
    }
  }
}

let \"AutocompleteInput" = React.component((props: props) => {
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let (focused, setFocused) = Bindings.ReactState.useBoolState(false)
  let lastToken = Shared.lastTokenOf(props.value)
  let {items} = Auto.useAutocomplete({kind: #profile, query: lastToken})
  let showDropdown = focused && lastToken->String.length > 0 && items->Array.length > 0
  let selectItem = item =>
    switch Shared.appendSelection(props.value, lastToken, item) {
    | Null.Value(next) => props.onChangeText(next)
    | Null => ()
    }
  <View style={Style.Array([Ui.relative])}>
    <Field.TextRoot>
      <Field.FocusInput
        label={props.label}
        value={props.value}
        placeholder={props.placeholder}
        keyboardAppearance={t.scheme}
        autoCorrect=false
        autoComplete=#off
        autoCapitalize=#none
        style={Style.Array([Field.pr2xl])}
        onChangeText={props.onChangeText}
        onFocus={() => setFocused(true)}
        onBlur={() => setFocused(false)}
        onSubmitEditing={props.onSubmitEditing}
      />
    </Field.TextRoot>
    {props.value->String.length > 0
      ? Field.clearButton(
          ~label=l(Lingui.msg({message: "Clear"})),
          ~onClear=() => props.onChangeText(""),
          ~right=8,
        )
      : React.null}
    {showDropdown ? <OverlayList items onSelect=selectItem /> : React.null}
  </View>
})
