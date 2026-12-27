type inputProps = {
  role?: [#combobox],
  @as("aria-controls") ariaControls?: string,
  @as("aria-expanded") ariaExpanded?: bool,
  @as("aria-autocomplete") ariaAutocomplete?: [#list],
  inputRef?: ReactRef.t<NativeTextInput.target>,
  testID: string,
  onChangeText: string => unit,
  label: string,
  value: string,
  keyboardType: [#"ascii-capable"],
  autoCapitalize: [#none],
  autoCorrect: bool,
  autoFocus: bool,
  autoComplete: [#off],
}

module Input = {
  type props = inputProps
  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

module GhostText = {
  type props = {value: string, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "GhostText"
}

@module("#/logger") @scope("logger")
external logError: (string, {"safeMessage": JsPromise.reason}) => unit = "error"
