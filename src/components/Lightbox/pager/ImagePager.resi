type props = {
  lightbox: Null.t<LightboxTypes.lightbox>,
  onRequestClose: unit => unit,
  onPressSave: string => unit,
  onPressShare: string => unit,
}

let make: React.component<props>
