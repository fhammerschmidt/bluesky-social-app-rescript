type props = DateFieldTypes.props
let utils = DateFieldUtils.utilities
let \"LabelText" = TextFieldUi.LabelText.make

@react.componentWithProps
let make = (
  {
    value,
    ?inputRef,
    onChangeDate,
    ?onConfirm,
    ?placeholder,
    label,
    ?isInvalid,
    ?accessibilityHint,
    ?maximumDate,
    ?minimumDate,
  }: props,
) => {
  let theme = RescriptUi.useTheme()
  let (isOpen, setOpen) = ReactState.useBoolState(false)
  let maximumDate = DateFieldUtils.nonempty(maximumDate)
  let minimumDate = DateFieldUtils.nonempty(minimumDate)
  let selectedDate = DateFieldUtils.isEmpty(value) ? maximumDate : Some(value)
  // Android selection is UTC midnight; the fallback with no bounds is now.
  let initialDate = switch selectedDate {
  | Some(date) => Date.fromString(DateFieldUtils.toSimpleDateString(date))
  | None => Date.make()
  }
  let selectableDates = switch (minimumDate, maximumDate) {
  | (None, None) => None
  | _ =>
    Some({
      ExpoJetpackDatePicker.start: minimumDate->Option.map(DateFieldUtils.toLocalMidnight),
      end: maximumDate->Option.map(DateFieldUtils.toLocalMidnight),
    })
  }
  let onChangeInternal = React.useCallback3(date => {
    setOpen(false)
    let formatted = DateFieldUtils.toSimpleDateString(JsDate.Date(date))
    onChangeDate(formatted)
    onConfirm->Option.forEach(confirm => confirm(formatted))
  }, (onChangeDate, onConfirm, setOpen))
  ReactState.useImperativeHandleRef(
    inputRef,
    () => {
      DateFieldTypes.focus: () => {
        NativeApi.Keyboard.dismiss()
        setOpen(true)
      },
      blur: () => setOpen(false),
    },
    [],
  )
  let onPress = React.useCallback0(() => setOpen(true))
  let onCancel = React.useCallback0(() => setOpen(false))
  <>
    <DateFieldButton label value ?placeholder onPress ?isInvalid ?accessibilityHint />
    {isOpen
      ? <ExpoJetpackDatePicker.Host colorScheme=theme.scheme>
          <ExpoJetpackDatePicker.Dialog
            initialDate={Date.toISOString(initialDate)}
            ?selectableDates
            showVariantToggle=false
            onDateSelected=onChangeInternal
            onDismissRequest=onCancel
          />
        </ExpoJetpackDatePicker.Host>
      : React.null}
  </>
}

let \"DateField" = make
