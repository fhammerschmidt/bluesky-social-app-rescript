@unboxed
type gutter =
  | @as(0) Zero
  | @as("compact") Compact
  | @as("base") Base
  | @as("wide") Wide

type gutters = {
  paddingTop: float,
  paddingRight: float,
  paddingBottom: float,
  paddingLeft: float,
}

let useGutters: array<gutter> => gutters
