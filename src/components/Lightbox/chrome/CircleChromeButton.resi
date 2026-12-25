type props<'event, 'result> = {
  icon: React.component<NativeSvg.props>,
  iconStyle?: NativeStyle.t,
  label: string,
  onPress?: 'event => 'result,
  testID?: string,
}

let \"CircleChromeButton": React.component<props<'event, 'result>>
let make: React.component<props<'event, 'result>>
