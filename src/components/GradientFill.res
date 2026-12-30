module Style = NativeStyle
type props = {gradient: Tokens.gradient, style?: Style.t}

@react.componentWithProps
let make = ({gradient, ?style}: props) => {
  if gradient.values->Array.length < 2 {
    JsError.throwWithMessage("Gradient must have at least 2 colors")
  }
  <ExpoLinearGradient.Background
    colors={gradient.values->Array.map(((_, color)) => color)}
    locations={gradient.values->Array.map(((location, _)) => location)}
    start={{x: 0., y: 0.}}
    end={{x: 1., y: 1.}}
    style={Style.Array([
      Alf.atoms->Dict.getUnsafe("absolute"),
      Alf.atoms->Dict.getUnsafe("inset_0"),
      style->Option.getOr(Style.Undefined),
    ])}
  />
}

let \"GradientFill" = make
