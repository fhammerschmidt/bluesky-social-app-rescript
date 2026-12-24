module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

// Android uses distinct system dialogs for the date and time.
let \"EndDatePicker" = React.component(({value, onChange, minimumDate}: EndDatePickerUi.props) => {
  let t = RescriptUi.useTheme()
  let {translate: l, i18n} = Lingui.useLingui()
  let (mode, setMode) = Bindings.ReactState.useNullVariantState(Null.null)
  // Match the existing React Compiler cache for both formatted labels.
  let (dateText, timeText) = React.useMemo3(
    () => (
      Lingui.dateWithOptions(i18n, value, {dateStyle: #medium}),
      EndDatePickerUi.formatDateTime(i18n, value, {timeStyle: #short}),
    ),
    (l, i18n, value),
  )
  <Bindings.NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm])}>
    <EndDatePickerUi.PickerButton
      testID="pollEndDateBtn"
      label={l(Lingui.msgTag`End date: ${Text(dateText)}`)}
      accessibilityHint={l(Lingui.msgTag`Opens a date picker`)}
      size=#large
      color=#secondary
      style={Style.Array([RescriptUi.flex1])}
      onPress={() => setMode(Null.Value(#date))}
    >
      <BadgeUi.ButtonText>{React.string(dateText)}</BadgeUi.ButtonText>
    </EndDatePickerUi.PickerButton>
    <EndDatePickerUi.PickerButton
      testID="pollEndTimeBtn"
      label={l(Lingui.msgTag`End time: ${Text(timeText)}`)}
      accessibilityHint={l(Lingui.msgTag`Opens a time picker`)}
      size=#large
      color=#secondary
      style={Style.Array([RescriptUi.flex1])}
      onPress={() => setMode(Null.Value(#time))}
    >
      <BadgeUi.ButtonText>{React.string(timeText)}</BadgeUi.ButtonText>
    </EndDatePickerUi.PickerButton>
    {switch mode {
    | Null.Null => React.null
    | Value(mode) =>
      <Bindings.ExpoDateTimePicker.Dialog
        value
        mode
        is24Hour={Bindings.ExpoLocalization.getCalendars()[0]
        ->Option.flatMap(Nullable.toOption)
        ->Option.flatMap(calendar => Nullable.toOption(calendar.uses24hourClock))}
        minimumDate
        themeVariant=t.scheme
        onValueChange={(_event, date) => {
          setMode(Null.null)
          EndDatePickerUi.changed(onChange, None, date)
        }}
        onDismiss={() => setMode(Null.null)}
      />
    }}
  </Bindings.NativeView>
})

let make = \"EndDatePicker"
