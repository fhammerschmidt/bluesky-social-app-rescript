type props = {
  testID?: string,
  href?: string,
  disabled: bool,
  modui: ProfileModeration.ui,
  style?: NativeStyle.t,
  hiderStyle?: NativeStyle.t,
  children?: React.element,
  iconSize: float,
  iconStyles: NativeStyle.t,
  profile: ProfileModeration.view,
  interpretFilterAsBlur?: bool,
}

let \"PostHider": React.component<props>
let make: React.component<props>
