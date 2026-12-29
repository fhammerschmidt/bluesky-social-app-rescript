type gradient = [#primary | #sky | #midnight | #sunrise | #sunset | #summer | #nordic | #bonfire]

type props = {
  style?: NativeStyle.t,
  gradient?: gradient,
  children?: React.element,
  start?: (float, float),
  end?: (float, float),
}

@react.componentWithProps
let make = ({?style, ?gradient, ?children, ?start, ?end}: props) => {
  let gradient = gradient->Option.getOr(#sky)
  let gradients = Tokens.gradients
  let selected = switch gradient {
  | #primary => gradients.primary
  | #sky => gradients.sky
  | #midnight => gradients.midnight
  | #sunrise => gradients.sunrise
  | #sunset => gradients.sunset
  | #summer => gradients.summer
  | #nordic => gradients.nordic
  | #bonfire => gradients.bonfire
  }
  let colors = selected.values->Array.map(((_, color)) => color)
  if (gradient :> string)->String.length < 2 {
    JsError.throwWithMessage("Gradient must have at least 2 colors")
  }
  <ExpoLinearGradient.TupleContent
    colors style={style->Option.getOr(NativeStyle.Undefined)} start end children
  />
}

let \"LinearGradientBackground" = make
