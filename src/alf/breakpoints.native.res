let \"BreakpointWidthContext" = BreakpointsShared.widthContext

let subscribeToWindowWidth = onChange => {
  let subscription = NativeDimensions.addEventListener("change", onChange)
  () => subscription->NativeDimensions.remove
}

let getWindowWidth = () => NativeDimensions.get("window").width

let useResponsiveWidth = () => {
  // A height-only change (for example the keyboard) is not a breakpoint change.
  let width = React.useSyncExternalStoreWithServerSnapshot(
    ~subscribe=subscribeToWindowWidth,
    ~getSnapshot=getWindowWidth,
    ~getServerSnapshot=getWindowWidth,
  )
  React.useContext(BreakpointsShared.widthContext)->Option.getOr(width)
}

let useBreakpoints = () => {
  let width = useResponsiveWidth()
  React.useMemo1(() => BreakpointsShared.getBreakpoints(width), [width])
}

// Preserve width-keyed result identity, even when the layout flags stay equal.
let useLayoutBreakpoints =
  @directive("'use no memo'") () => {
    let width = useResponsiveWidth()
    React.useMemo1(() => {
      let breakpoints = BreakpointsShared.getLayoutBreakpoints(width)
      // Native has no right rail, so the feed modules and centered column stay put.
      {...breakpoints, rightNavVisible: false, centerColumnOffset: false}
    }, [width])
  }
