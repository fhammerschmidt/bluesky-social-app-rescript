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
