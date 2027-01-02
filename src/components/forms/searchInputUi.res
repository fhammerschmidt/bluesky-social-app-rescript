module Style = NativeStyle
module Ui = RescriptUi

// Search owns the optional label, clear action and hotkey; the remaining
// supported input fields and combobox attributes use their native types.
type props = {
  ...NativeTextInput.Field.options,
  label?: string,
  placeholder?: Null.t<string>,
  isInvalid?: bool,
  inputRef?: ReactRef.t<NativeTextInput.target>,
  secureTextEntry?: bool,
  children?: React.element,
  onClearText?: unit => unit,
  hotkey?: bool,
  ref?: ReactRef.t<NativeTextInput.target>,
  role?: [#combobox],
  @as("aria-controls") ariaControls?: string,
  @as("aria-expanded") ariaExpanded?: bool,
  @as("aria-autocomplete") ariaAutocomplete?: [#list],
}

module ClearButton = {
  type props = {
    testID: string,
    onPress: option<unit => unit>,
    label: string,
    hitSlop: Ui.hitSlop,
    size: [#tiny],
    shape: [#round],
    variant: [#ghost],
    color: [#secondary],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ClearIcon = {
  type props = {icon: TEMPLATE.icon, size: [#xs]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/state/events")
external listenFocusSearch: (unit => unit) => unit => unit = "listenFocusSearch"

@module("#/alf") @scope("atoms") external myAuto: Style.t = "my_auto"
@module("#/alf") @scope("atoms") external inset0: Style.t = "inset_0"
