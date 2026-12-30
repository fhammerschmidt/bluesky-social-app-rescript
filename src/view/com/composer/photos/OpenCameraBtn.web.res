type props = {
  disabled?: bool,
  onAdd: array<MediaImageTypes.composerImage> => unit,
}

@react.componentWithProps
let make = (_: props) => React.null

let \"OpenCameraBtn" = make
