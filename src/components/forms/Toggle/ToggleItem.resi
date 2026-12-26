type state = {
  name: string,
  selected: bool,
  disabled: bool,
  isInvalid: bool,
  hovered: bool,
  pressed: bool,
  focused: bool,
}

type props = {
  children: ReactElements.RenderChild.t<state>,
  name: string,
  label: string,
  value?: bool,
  disabled?: bool,
  onChange?: bool => unit,
  isInvalid?: bool,
  style?: NativeStyle.t,
  @as("type") kind?: ToggleGroup.mode,
  highlightRow?: bool,
  hitSlop?: NativeEvents.hitSlopInput,
  testID?: string,
}

let useItemContext: unit => state
let \"Item": React.component<props>
let make: React.component<props>
