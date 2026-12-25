type props = {
  testID?: string,
  href?: string,
  disabled: bool,
  modui: Bindings.ProfileModeration.ui,
  style?: Bindings.NativeStyle.t,
  hiderStyle?: Bindings.NativeStyle.t,
  children?: React.element,
  iconSize: float,
  iconStyles: Bindings.NativeStyle.t,
  profile: Bindings.ProfileModeration.view,
  interpretFilterAsBlur?: bool,
}

let \"PostHider": React.component<props>
let make: React.component<props>
