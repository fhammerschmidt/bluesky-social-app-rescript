module Style = NativeStyle

type props = DateFieldTypes.props
let utils = DateFieldUtils.utilities
let \"LabelText" = TextFieldUi.LabelText.make

type baseProps = {
  accessibilityLabel: option<string>,
  accessibilityHint: option<string>,
  testID: option<string>,
  value: option<string>,
  onChange: option<NativeWeb.dateChange => unit>,
  onFocus: option<NativeWeb.focusEvent => unit>,
  onBlur: option<NativeWeb.focusEvent => unit>,
  placeholder: option<string>,
  min: option<string>,
  max: option<string>,
  style: Style.t,
}

let inputBase = ReactState.forwardRefWithRefs((
  {
    accessibilityLabel,
    accessibilityHint,
    testID,
    value,
    onChange,
    onFocus,
    onBlur,
    placeholder,
    min,
    max,
    style,
  }: baseProps,
  ref,
) =>
  NativeWeb.createDateOnlyInput({
    ref,
    kind: #date,
    ariaLabel: accessibilityLabel,
    ariaDescription: accessibilityHint,
    testID,
    value,
    onChange,
    onFocus,
    onBlur,
    placeholder,
    min,
    max,
    style: Style.Array([
      NativeApi.flattenStyle(style),
      Style.Object(
        dict{"background": JsValue.toUnknown("transparent"), "border": JsValue.toUnknown(0)},
      ),
    ]),
  })
)

ReactElements.setComponentDisplayName(inputBase, "InputBase")

type inputProps = {
  value: string,
  inputRef?: ReactRef.t<DateFieldTypes.handle>,
  label: string,
  onChange: NativeWeb.dateChange => unit,
  testID?: string,
  accessibilityHint?: string,
  max?: string,
  min?: string,
}

@module("#/components/forms/TextField")
external createInput: React.component<baseProps> => React.component<inputProps> = "createInput"

module Input = {
  let make = createInput(inputBase)
}

@react.componentWithProps
let make = (
  {
    value,
    ?inputRef,
    onChangeDate,
    ?onConfirm,
    label,
    ?isInvalid,
    ?testID,
    ?accessibilityHint,
    ?maximumDate,
    ?minimumDate,
  }: props,
) => {
  let handleOnChange = React.useCallback2((event: NativeWeb.dateChange) => {
    let date = switch event.target["valueAsDate"]->Nullable.toOption {
    | Some(date) => JsDate.Date(date)
    | None => Text(event.target["value"])
    }
    if !DateFieldUtils.isEmpty(date) {
      let formatted = DateFieldUtils.toSimpleDateString(date)
      onChangeDate(formatted)
      onConfirm->Option.forEach(confirm => confirm(formatted))
    }
  }, (onChangeDate, onConfirm))
  <TextFieldUi.Root ?isInvalid>
    <TextFieldUi.Icon icon=SvgIconCalendarDays.\"CalendarDays_Stroke2_Corner0_Rounded" />
    <Input
      value={DateFieldUtils.isEmpty(value) ? "" : DateFieldUtils.toSimpleDateString(value)}
      ?inputRef
      label
      onChange=handleOnChange
      ?testID
      ?accessibilityHint
      max=?{maximumDate->DateFieldUtils.nonempty->Option.map(DateFieldUtils.toSimpleDateString)}
      min=?{minimumDate->DateFieldUtils.nonempty->Option.map(DateFieldUtils.toSimpleDateString)}
    />
  </TextFieldUi.Root>
}

let \"DateField" = make
