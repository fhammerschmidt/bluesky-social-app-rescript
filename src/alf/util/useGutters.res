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

type edges = {top: gutter, right: gutter, bottom: gutter, left: gutter}

let resolve = (gutter, breakpoint) => {
  let space = AlfSdk.space
  let wideScreen = switch breakpoint {
  | Some(#gtMobile | #gtTablet) => true
  | _ => false
  }
  switch gutter {
  | Zero => 0.0
  | Compact => wideScreen ? space.md : space.sm
  | Base => wideScreen ? space.xl : space.lg
  | Wide => wideScreen ? space._3xl : space.xl
  }
}

let useGutters = input => {
  let {activeBreakpoint} = Breakpoints.useBreakpoints()
  let top = input->Array.getUnsafe(0)
  let {right, bottom, left} = switch input->Array.get(1) {
  | None => {top, right: top, bottom: top, left: top}
  | Some(right) =>
    switch input->Array.get(2) {
    | None => {top, right, bottom: top, left: right}
    | Some(bottom) => {top, right, bottom, left: input->Array.getUnsafe(3)}
    }
  }
  {
    paddingTop: resolve(top, activeBreakpoint),
    paddingRight: resolve(right, activeBreakpoint),
    paddingBottom: resolve(bottom, activeBreakpoint),
    paddingLeft: resolve(left, activeBreakpoint),
  }
}
