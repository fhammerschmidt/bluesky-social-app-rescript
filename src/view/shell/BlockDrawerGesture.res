/** Attach the native gesture to the scroll view itself, not an outer wrapper. */
@react.component
let make = (~children) => {
  let drawerGesture = React.useContext(DrawerLayout.gestureContext)
  let gesture = GestureHandler.useBlockedNativeGesture({
    shouldCancelWhenOutside: false,
    block: drawerGesture,
  })
  <GestureHandler.NativeDetector gesture>{children}</GestureHandler.NativeDetector>
}

let \"BlockDrawerGesture" = make
