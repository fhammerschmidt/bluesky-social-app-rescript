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
