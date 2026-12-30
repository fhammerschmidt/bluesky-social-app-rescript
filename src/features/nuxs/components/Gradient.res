type props = {style?: NativeStyle.t}

// A low-opacity, absolutely positioned primary-color gradient overlay.
@react.componentWithProps
let make = ({?style}: props) => {
  let theme = RescriptUi.useTheme()
  <ExpoLinearGradient.Background
    colors={[
      RescriptUi.alpha(theme.palette.primary_500, 0.2),
      RescriptUi.alpha(theme.palette.primary_500, 0.1),
    ]}
    locations={[0., 1.]}
    start={{x: 0., y: 0.}}
    end={{x: 1., y: 0.}}
    style={NativeStyle.Array([
      RescriptUi.absolute,
      RescriptUi.inset0,
      style->Option.getOr(NativeStyle.Undefined),
    ])}
  />
}

let \"Gradient" = make
