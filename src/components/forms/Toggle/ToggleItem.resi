type state = {
  name: string,
  selected: bool,
  disabled: bool,
  isInvalid: bool,
  hovered: bool,
  pressed: bool,
  focused: bool,
}

type props<'result> = {
  highlightRow?: bool,
  name: string,
  @as("type") kind?: ToggleGroup.mode,
  label: string,
  value?: bool,
  disabled?: bool,
  isInvalid?: bool,
  style?: NativeStyle.t,
  hitSlop?: NativeEvents.hitSlopInput,
  onChange?: bool => 'result,
  testID?: string,
  children: ReactElements.RenderChild.t<state>,
}

let useItemContext: unit => state
let \"Item": React.component<props<'result>>
let make: React.component<props<'result>>
