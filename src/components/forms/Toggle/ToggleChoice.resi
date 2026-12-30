type flags = {hovered: bool, focused: bool, selected: bool, disabled: bool, isInvalid: bool}

type styleInput = {
  theme: RescriptUi.theme,
  hovered: bool,
  focused: bool,
  selected: bool,
  disabled: bool,
  isInvalid: bool,
}

type styles = {
  baseStyles: array<NativeStyle.t>,
  baseHoverStyles: array<NativeStyle.t>,
  indicatorStyles: array<NativeStyle.t>,
}

type labelProps = {style?: NativeStyle.t, children?: React.element}

type empty = {}

type labeledProps = {label: string, selected: bool}

let createSharedToggleStyles: styleInput => styles
let \"LabelText": React.component<labelProps>
let \"Checkbox": React.component<empty>
let \"BaseRadio": React.component<flags>
let \"Radio": React.component<empty>
let \"RadioWithLabel": React.component<labeledProps>

module LabelTextView: {
  type props = labelProps
  let make: React.component<props>
}

module CheckboxView: {
  let make: React.component<empty>
}

module RadioView: {
  let make: React.component<empty>
}
