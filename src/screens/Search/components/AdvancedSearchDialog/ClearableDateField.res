module Lingui = Bindings.Lingui
module Style = NativeStyle
module Ui = RescriptUi
module View = NativeView
module Field = AdvancedSearchFieldUi

// The date picker requires a valid date, so default to today.
let \"DEFAULT_DATE" = DateFieldUtils.toSimpleDateString(JsDate.Date(Date.make()))

type props = {
  label: string,
  value: string,
  active: bool,
  accessibilityHint: option<string>,
  maximumDate: option<string>,
  minimumDate: option<string>,
  onConfirm: string => unit,
  onClear: unit => unit,
}

let \"ClearableDateField" = React.component((props: props) => {
  let {translate: l} = Lingui.useLingui()
  <View style={Style.Array([Ui.wFull, Ui.relative])}>
    {/* An empty value renders the placeholder until a date is confirmed. */}
    <DateField
      label={props.label}
      value={JsDate.Text(props.active ? props.value : "")}
      placeholder={l(
        Lingui.msg({message: "Any date", comment: "Placeholder text for a date picker"}),
      )}
      accessibilityHint=?{props.accessibilityHint}
      maximumDate={JsDate.Text(props.maximumDate->Option.getOr(\"DEFAULT_DATE"))}
      minimumDate=?{props.minimumDate->Option.map(value => JsDate.Text(value))}
      // Activation is driven by onConfirm, not iOS scroll-time changes.
      onChangeDate={_ => ()}
      onConfirm={props.onConfirm}
    />
    {props.active
      ? // Leave space for the browser's native date-picker icon.
        Field.clearButton(
          ~label=l(Lingui.msg({message: "Clear date"})),
          ~onClear=props.onClear,
          ~right=16,
        )
      : React.null}
  </View>
})
