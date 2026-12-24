// iOS combined wheel.
let \"EndDatePicker" = React.component(({value, onChange, minimumDate}: EndDatePickerUi.props) => {
  let t = RescriptUi.useTheme()
  let {i18n} = Bindings.Lingui.useLingui()
  <Bindings.ExpoDateTimePicker.Spinner
    testID="pollEndDatePicker"
    style={Bindings.NativeStyle.Array([RescriptUi.wFull])}
    value
    onValueChange={(_event, date) => EndDatePickerUi.changed(onChange, None, date)}
    mode=#datetime
    display=#spinner
    minimumDate
    themeVariant=t.scheme
    locale={EndDatePickerUi.toAppleLocale(Bindings.Lingui.locale(i18n))}
  />
})

let make = \"EndDatePicker"
