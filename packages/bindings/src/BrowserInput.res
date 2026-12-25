type target
@get external target: ReactEvent.Form.t => target = "target"
@get external value: target => string = "value"

// The React DOM intrinsic types restrict min/max/value to strings, while the
// original range receives numeric props. Preserve those values and the old
// Firefox orient attribute without conversion or an extra component.
type rangeProps = {
  @as("type") type_: [#range],
  min: float,
  max: float,
  value: float,
  @as("aria-label") ariaLabel: string,
  style: ReactDOMStyle.t,
  onChange: ReactEvent.Form.t => unit,
  orient: [#vertical],
}

@module("react/jsx-runtime") external range: (@as("input") _, rangeProps) => React.element = "jsx"
