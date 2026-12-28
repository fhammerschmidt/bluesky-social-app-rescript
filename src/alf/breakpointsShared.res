type breakpoint = [#gtPhone | #gtMobile | #gtTablet]
type thresholds = {phone: float, mobile: float, tablet: float, rightNav: float}

type responsive = {
  gtPhone: bool,
  gtMobile: bool,
  gtTablet: bool,
  activeBreakpoint: option<breakpoint>,
}

type layout = {rightNavVisible: bool, centerColumnOffset: bool, leftNavMinimal: bool}

type centerProps = {
  gtMobile: bool,
  isWithinDialog: bool,
  isWithinSplitView: bool,
  isWithinOffsetView: bool,
  disabled?: bool,
}

let thresholds = {phone: 500.0, mobile: 800.0, tablet: 1300.0, rightNav: 1100.0}
let \"BREAKPOINTS" = thresholds

/** The available width inside a native sheet or other contained surface. */
let widthContext: React.Context.t<option<float>> = React.createContext(None)

let \"BreakpointWidthContext" = widthContext

let responsive = (~gtPhone, ~gtMobile, ~gtTablet) => {
  let activeBreakpoint = if gtTablet {
    Some(#gtTablet)
  } else if gtMobile {
    Some(#gtMobile)
  } else if gtPhone {
    Some(#gtPhone)
  } else {
    None
  }
  {gtPhone, gtMobile, gtTablet, activeBreakpoint}
}

let getBreakpoints = width =>
  responsive(
    ~gtPhone=width >= thresholds.phone,
    ~gtMobile=width >= thresholds.mobile,
    ~gtTablet=width >= thresholds.tablet,
  )

let getLayoutBreakpoints = width => {
  rightNavVisible: width >= thresholds.rightNav,
  centerColumnOffset: width >= thresholds.rightNav && width <= thresholds.tablet,
  leftNavMinimal: width <= thresholds.tablet,
}

/** Always false on web, where Layout.Center centers and offsets the column. */
let shouldCenterNativeTabletContent = (
  {gtMobile, isWithinDialog, isWithinSplitView, isWithinOffsetView, ?disabled}: centerProps,
) =>
  !AppEnv.isWeb &&
  gtMobile &&
  !isWithinDialog &&
  !isWithinSplitView &&
  !isWithinOffsetView &&
  !(disabled->Option.getOr(false))
