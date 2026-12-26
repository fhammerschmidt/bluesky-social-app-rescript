type mode = [#radio | #checkbox]
type fieldChange = {name: string, value: bool}

type context = {
  values: array<string>,
  @as("type") kind: mode,
  disabled: bool,
  maxSelectionsReached: bool,
  setFieldValue: fieldChange => unit,
}

type props = {
  children: React.element,
  values: array<string>,
  onChange: array<string> => unit,
  disabled?: bool,
  @as("type") kind?: mode,
  maxSelections?: float,
  label: string,
  style?: NativeStyle.t,
}

let useGroupContext: unit => context
let \"Group": React.component<props>
let make: React.component<props>
