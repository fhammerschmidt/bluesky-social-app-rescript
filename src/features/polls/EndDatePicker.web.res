module Style = NativeStyle
module Lingui = Bindings.Lingui

type baseProps = {
  accessibilityLabel: option<string>,
  testID: option<string>,
  value: option<string>,
  onChange: option<NativeWeb.inputChange => unit>,
  onFocus: option<NativeWeb.focusEvent => unit>,
  onBlur: option<NativeWeb.focusEvent => unit>,
  min: option<string>,
  max: option<string>,
  style: Style.t,
}

let inputBase = React.component((
  {accessibilityLabel, testID, value, onChange, onFocus, onBlur, min, max, style}: baseProps,
) =>
  NativeWeb.createDateInput({
    kind: #"datetime-local",
    ariaLabel: accessibilityLabel,
    testID,
    value,
    onChange,
    onFocus,
    onBlur,
    min,
    max,
    style: Style.Array([
      NativeApi.flattenStyle(style),
      Style.Object(
        dict{
          "background": JsValue.toUnknown("transparent"),
          "border": JsValue.toUnknown(0.),
        },
      ),
    ]),
  })
)

type inputProps = {
  testID: string,
  label: string,
  value: string,
  min: string,
  onChange: NativeWeb.inputChange => unit,
}

@module("#/components/forms/TextField")
external createInput: React.component<baseProps> => React.component<inputProps> = "createInput"

module Input = {
  let make = createInput(inputBase)
}

module Root = {
  type props = {children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module Icon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/forms/TextField") external make: React.component<props> = "Icon"
}

// Local YYYY-MM-DDTHH:mm, not UTC.
let toInputValue = date => {
  let pad = number => JsValue.toString(number)->String.padStart(2, "0")
  let year = JsValue.toString(Date.getFullYear(date))->String.padStart(4, "0")
  `${year}-${pad(Date.getMonth(date)->Int.toFloat +. 1.)}-${pad(
      Date.getDate(date)->Int.toFloat,
    )}T${pad(Date.getHours(date)->Int.toFloat)}:${pad(Date.getMinutes(date)->Int.toFloat)}`
}

let \"EndDatePicker" = React.component(({value, onChange, minimumDate}: EndDatePickerUi.props) => {
  let {translate: l} = Lingui.useLingui()
  <Root>
    <Icon icon={SvgIconCalendarDays.\"CalendarDays_Stroke2_Corner0_Rounded"} />
    <Input
      testID="pollEndDateInput"
      label={l(Lingui.msgTag`Poll end date and time`)}
      value={toInputValue(value)}
      min={toInputValue(minimumDate)}
      onChange={event => {
        let date = Date.fromString(event.target["value"])
        if !Float.isNaN(Date.getTime(date)) {
          // A time inside a DST gap parses to a different local time.
          onChange(date, Some({skipped: toInputValue(date) !== event.target["value"]}))
        }
      }}
    />
  </Root>
})

let make = \"EndDatePicker"
