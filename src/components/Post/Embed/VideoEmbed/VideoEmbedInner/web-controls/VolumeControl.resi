type props = {
  muted: bool,
  changeMuted: ReactState.BoolUpdate.update => unit,
  hovered: bool,
  onHover: unit => unit,
  onEndHover: unit => unit,
  drawFocus: unit => unit,
}

let \"VolumeControl": React.component<props>
let make: React.component<props>
