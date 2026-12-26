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

// Constructors for existing raw JSX prop orders; renamed `type` must stay before
// other properties when a TypeScript caller's shape is preserved.
@obj
external styledProps: (
  ~name: string,
  ~\"type": ToggleGroup.mode,
  ~label: string,
  ~style: NativeStyle.t,
  ~children: ReactElements.RenderChild.t<state>,
) => props = ""

@obj
external hitSlopProps: (
  ~name: string,
  ~\"type": ToggleGroup.mode,
  ~label: string,
  ~hitSlop: NativeEvents.hitSlopInput,
  ~children: ReactElements.RenderChild.t<state>,
) => props = ""

@obj
external valueProps: (
  ~name: string,
  ~\"type": ToggleGroup.mode,
  ~label: string,
  ~value: bool,
  ~onChange: bool => 'result,
  ~children: ReactElements.RenderChild.t<state>,
) => props = ""
