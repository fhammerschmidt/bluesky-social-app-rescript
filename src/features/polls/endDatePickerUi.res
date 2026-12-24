type options = {skipped?: bool}
type props = {value: Date.t, onChange: (Date.t, option<options>) => unit, minimumDate: Date.t}

// Preserve the native picker's original single-argument callback, rather than
// supplying a second explicit undefined argument from an uncurried function.
@send
external changed: ((Date.t, option<options>) => unit, option<unknown>, Date.t) => unit = "call"

@module("#/components/forms/DateField/utils")
external toAppleLocale: string => string = "toAppleLocale"

type timeOptions = {timeStyle: [#short]}

@module("#/lib/strings/time")
external formatDateTime: (Bindings.Lingui.i18n, Date.t, timeOptions) => string = "formatDateTime"

module PickerButton = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    size: [#large],
    color: [#secondary],
    style: Bindings.NativeStyle.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
