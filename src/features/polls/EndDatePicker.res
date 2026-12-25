// iOS combined wheel.
let \"EndDatePicker" = React.component(({value, onChange, minimumDate}: EndDatePickerUi.props) => {
  let t = RescriptUi.useTheme()
  let {i18n} = Lingui.useLingui()
  <ExpoDateTimePicker.Spinner
    testID="pollEndDatePicker"
    style={NativeStyle.Array([RescriptUi.wFull])}
    value
    onValueChange={(_event, date) => EndDatePickerUi.changed(onChange, None, date)}
    mode=#datetime
    display=#spinner
    minimumDate
    themeVariant=t.scheme
    locale={EndDatePickerUi.toAppleLocale(Lingui.locale(i18n))}
  />
})

let make = \"EndDatePicker"
