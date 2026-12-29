let \"BreakpointWidthContext" = BreakpointsShared.widthContext

let useBreakpoints = () => {
  let gtPhone = ReactResponsive.useMediaQueryWidth({minWidth: BreakpointsShared.thresholds.phone})
  let gtMobile = ReactResponsive.useMediaQueryWidth({minWidth: BreakpointsShared.thresholds.mobile})
  let gtTablet = ReactResponsive.useMediaQueryWidth({minWidth: BreakpointsShared.thresholds.tablet})
  React.useMemo3(
    () => BreakpointsShared.responsive(~gtPhone, ~gtMobile, ~gtTablet),
    (gtPhone, gtMobile, gtTablet),
  )
}

let useLayoutBreakpoints = (): BreakpointsShared.layout => {
  let rightNavVisible = ReactResponsive.useMediaQueryWidth({
    minWidth: BreakpointsShared.thresholds.rightNav,
  })
  let centerColumnOffset = ReactResponsive.useMediaQueryWidth({
    minWidth: BreakpointsShared.thresholds.rightNav,
    maxWidth: BreakpointsShared.thresholds.tablet,
  })
  let leftNavMinimal = ReactResponsive.useMediaQueryWidth({
    maxWidth: BreakpointsShared.thresholds.tablet,
  })
  {rightNavVisible, centerColumnOffset, leftNavMinimal}
}
