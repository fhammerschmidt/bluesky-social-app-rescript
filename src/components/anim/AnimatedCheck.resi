type handle = {play: option<unit => unit> => unit}
@send external play: handle => unit = "play"

type props = {
  fill?: string,
  width?: float,
  height?: float,
  size?: string,
  gradient?: string,
  style?: NativeStyle.t,
  viewBox?: string,
  testID?: string,
  playOnMount?: bool,
  ref?: ReactRef.t<handle>,
}

@react.componentWithProps
let make: React.component<props>

let \"AnimatedCheck": React.component<props>
