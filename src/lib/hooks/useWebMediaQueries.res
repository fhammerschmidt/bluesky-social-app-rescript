type responsive = {
  isMobile: bool,
  isTablet: bool,
  isTabletOrMobile: bool,
  isTabletOrDesktop: bool,
  isDesktop: bool,
}

/** Deprecated: use ALF breakpoints instead. */
let useWebMediaQueries = () => {
  let {gtMobile, gtTablet} = Breakpoints.useBreakpoints()
  let isDesktop = gtTablet
  let isTablet = gtMobile && !gtTablet
  let isMobile = !gtMobile
  {
    isMobile,
    isTablet,
    isTabletOrMobile: isMobile || isTablet,
    isTabletOrDesktop: isDesktop || isTablet,
    isDesktop,
  }
}
