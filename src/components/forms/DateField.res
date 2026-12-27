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
    ?testID,
    label,
    ?isInvalid,
    ?accessibilityHint,
    ?maximumDate,
    ?minimumDate,
  }: props,
) => {
  let {translate: l, i18n} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let control = BadgeUi.useDialogControl()
  let maximumDate = DateFieldUtils.nonempty(maximumDate)
  let minimumDate = DateFieldUtils.nonempty(minimumDate)
  let fallbackDate = switch maximumDate {
  | Some(date) => DateFieldUtils.toSimpleDateString(date)
  | None => DateFieldUtils.toSimpleDateString(JsDate.Date(Date.make()))
  }
  let currentDate = () =>
    DateFieldUtils.isEmpty(value) ? fallbackDate : DateFieldUtils.toSimpleDateString(value)
  let (draft, setDraft) = ReactState.useLazyStringState(currentDate)
  let onChangeInternal = React.useCallback1((date: option<Date.t>) =>
    date->Option.forEach(date => {
      let formatted = DateFieldUtils.toSimpleDateString(JsDate.Date(date))
      setDraft(formatted)
      onChangeDate(formatted)
    })
  , [onChangeDate])
  let openPicker = () => {
    NativeApi.Keyboard.dismiss()
    let date = currentDate()
    setDraft(date)
    BadgeUi.openDialog(control)
  }
  ReactState.useImperativeHandleRef3(
    inputRef,
    () => {DateFieldTypes.focus: openPicker, blur: () => BadgeUi.close(control)},
    (control, value, fallbackDate),
  )
  <>
    <DateFieldButton label value ?placeholder onPress=openPicker ?isInvalid ?accessibilityHint />
    <DateFieldUi.DialogOuter control ?testID nativeOptions={{preventExpansion: true}}>
      <DateFieldUi.DialogHandle />
      <DateFieldUi.DialogScrollableInner label>
        <NativeView style=RescriptUi.gapLg>
          <NativeView
            style={NativeStyle.Array([
              RescriptUi.relative,
              RescriptUi.wFull,
              RescriptUi.alignCenter,
            ])}
          >
            <ExpoDateTimePicker.DateSpinner
              style=RescriptUi.wFull
              value={Date.fromString(draft)}
              onValueChange={(_, date) => onChangeInternal(date)}
              mode=#date
              display=#spinner
              timeZoneName=#UTC
              themeVariant=theme.scheme
              locale={DateFieldUtils.toAppleLocale(Lingui.locale(i18n))}
              testID={`${JsValue.toString(testID)}-datepicker`}
              maximumDate=?{maximumDate->Option.map(date =>
                Date.fromString(DateFieldUtils.toSimpleDateString(date))
              )}
              minimumDate=?{minimumDate->Option.map(date =>
                Date.fromString(DateFieldUtils.toSimpleDateString(date))
              )}
            />
          </NativeView>
          <AgeAssuranceDialogUi.Button
            label={l(Lingui.msgTag`Done`)}
            onPress={() => {
              // Commit the displayed date even if the user did not scroll.
              onChangeDate(draft)
              onConfirm->Option.forEach(confirm => confirm(draft))
              BadgeUi.close(control)
            }}
            size=#large
            color=#primary
            variant=#solid
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Done`)}</BadgeUi.ButtonText>
          </AgeAssuranceDialogUi.Button>
        </NativeView>
      </DateFieldUi.DialogScrollableInner>
    </DateFieldUi.DialogOuter>
  </>
}

let \"DateField" = make
