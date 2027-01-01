// React Native accepts native style objects, registered IDs, nested arrays
// and absent/false entries. The unboxed constructors preserve those JS shapes.
@unboxed
type rec t =
  | Object(dict<unknown>)
  | Registered(float)
  | Array(array<t>)
  | @as(null) Null
  | @as(undefined) Undefined
  | @as(false) False

// An optional component prop must not wrap a native undefined style in
// Some(undefined), whose ReScript runtime representation is a boxed value.
let optionalProp = style =>
  switch style {
  | Undefined => None
  | _ => Some(style)
  }

// Native style objects accept this closed padding record without copying it.
type padding = {
  paddingTop?: float,
  paddingBottom?: float,
  paddingLeft?: float,
  paddingRight?: float,
}

external padding: padding => t = "%identity"
@get @return(nullable) external colorValue: dict<unknown> => option<unknown> = "color"

@get external borderRadius: t => float = "borderRadius"
