type props<'event> = {
  icon: React.component<Bindings.NativeSvg.props>,
  iconStyle?: Bindings.NativeStyle.t,
  label: string,
  onPress?: 'event => unit,
  testID?: string,
}

let \"CircleChromeButton": React.component<props<'event>>
let make: React.component<props<'event>>
