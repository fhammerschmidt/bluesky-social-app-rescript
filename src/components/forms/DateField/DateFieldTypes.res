type handle = {focus: unit => unit, blur: unit => unit}

type props = {
  label: string,
  value: JsDate.value,
  placeholder?: string,
  accessibilityHint?: string,
  maximumDate?: JsDate.value,
  minimumDate?: JsDate.value,
  onChangeDate: string => unit,
  onConfirm?: string => unit,
  inputRef?: ReactRef.t<handle>,
  isInvalid?: bool,
  testID?: string,
}
