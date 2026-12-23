module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Ui = RescriptUi
module View = Bindings.NativeView
module Field = AdvancedSearchFieldUi

@module("#/components/forms/DateField/utils")
external toSimpleDateString: Date.t => string = "toSimpleDateString"

// The date picker requires a valid date, so default to today.
let \"DEFAULT_DATE" = Date.make()->toSimpleDateString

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
    <Field.DateField
      label={props.label}
      value={props.active ? props.value : ""}
      placeholder={l(
        Lingui.msg({message: "Any date", comment: "Placeholder text for a date picker"}),
      )}
      accessibilityHint={props.accessibilityHint}
      maximumDate={props.maximumDate->Option.getOr(\"DEFAULT_DATE")}
      minimumDate={props.minimumDate}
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
