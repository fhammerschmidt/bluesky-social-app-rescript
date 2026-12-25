type activeProps = {active: bool}

type props = {
  testID?: string,
  modui: Nullable.t<Bindings.ProfileModeration.ui>,
  ignoreMute?: bool,
  style?: Bindings.NativeStyle.t,
  activeStyle?: Bindings.NativeStyle.t,
  childContainerStyle?: Bindings.NativeStyle.t,
  children?: Bindings.ReactElements.RenderChild.t<activeProps>,
}

let \"ContentHider": React.component<props>
let make: React.component<props>
