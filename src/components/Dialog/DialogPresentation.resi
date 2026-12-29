module OuterView: {
  let make: React.component<DialogPresentationTypes.outerProps>
}

module BackdropView: {
  type props = {}
  let make: React.component<props>
}

let \"Outer": React.component<DialogPresentationTypes.outerProps>
let \"Backdrop": React.component<BackdropView.props>
