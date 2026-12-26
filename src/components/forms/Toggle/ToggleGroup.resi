type mode = [#radio | #checkbox]
type fieldChange = {name: string, value: bool}

type context = {
  values: array<string>,
  @as("type") kind: mode,
  disabled: Null.t<bool>,
  maxSelectionsReached: bool,
  setFieldValue: fieldChange => unit,
}

type props = {
  label: string,
  @as("type") kind?: mode,
  maxSelections?: float,
  disabled?: Null.t<bool>,
  values: array<string>,
  onChange: array<string> => unit,
  style?: NativeStyle.t,
  children: React.element,
}

let useGroupContext: unit => context
let \"Group": React.component<props>
let make: React.component<props>
