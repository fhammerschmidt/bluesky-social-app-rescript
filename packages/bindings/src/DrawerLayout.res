@module("react-native-drawer-layout")
external gestureContext: React.Context.t<option<GestureHandler.panGesture>> = "DrawerGestureContext"

type gestureConfig

@val @scope("Object")
external withGestureOffsets: (@as(json`{}`) _, gestureConfig, 'overrides) => gestureConfig =
  "assign"

module DrawerView = {
  type props = {
    renderDrawerContent: unit => React.element,
    drawerStyle: NativeStyle.t,
    configureGestureHandler: gestureConfig => gestureConfig,
    @as("open") open_: bool,
    onOpen: unit => unit,
    onClose: unit => unit,
    swipeEdgeWidth: float,
    swipeMinVelocity: float,
    swipeMinDistance: float,
    drawerType: [#slide | #front],
    overlayStyle: NativeStyle.t,
    children: React.element,
  }

  @module("react-native-drawer-layout") external make: React.component<props> = "Drawer"
}
