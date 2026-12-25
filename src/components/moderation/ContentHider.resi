type activeProps = {active: bool}

type props = {
  testID?: string,
  modui: Nullable.t<ProfileModeration.ui>,
  ignoreMute?: bool,
  style?: NativeStyle.t,
  activeStyle?: NativeStyle.t,
  childContainerStyle?: NativeStyle.t,
  children?: ReactElements.RenderChild.t<activeProps>,
}

let \"ContentHider": React.component<props>
let make: React.component<props>
