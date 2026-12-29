let useHeaderOffset = () => {
  let {gtMobile} = Breakpoints.useBreakpoints()
  let fontScale = NativeDimensions.useWindowDimensions()->NativeDimensions.fontScale
  let insets = NativeSafeArea.useInsets()
  if gtMobile && AppEnv.isWeb {
    0.
  } else {
    let navBarHeight = 52. + (AppEnv.isNative ? insets.top : 0.)
    let tabBarPad = 10. + 10. + 3. // padding + border
    let tabBarText = 20. * fontScale
    navBarHeight + tabBarPad + tabBarText - 4. // empirical layout adjustment
  }
}
