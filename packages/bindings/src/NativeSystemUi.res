module StatusBar = {
  type props = {
    animated: bool,
    style: [#light | #dark],
    hidden: bool,
    verticalBarBehaviorIOS?: [#automatic | #disabled],
  }

  @module("expo-status-bar") external make: React.component<props> = "StatusBar"
}

module NavigationBar = {
  type props = {style: [#light | #dark], hidden: bool}
  @module("expo-navigation-bar") external make: React.component<props> = "NavigationBar"
}

module Orientation = {
  type lock

  @module("expo-screen-orientation") @scope("OrientationLock")
  external portraitUp: lock = "PORTRAIT_UP"

  type unlockFn = unit => promise<unit>
  type lockFn = lock => promise<unit>
  @module("expo-screen-orientation") external unlockValue: unlockFn = "unlockAsync"
  @module("expo-screen-orientation") external lockValue: lockFn = "lockAsync"
}

@module("@bsky.app/expo-bluesky-swiss-army") @scope("PlatformInfo")
external getIsReducedMotionEnabled: unit => bool = "getIsReducedMotionEnabled"

@module("expo-system-ui")
external setBackgroundColorAsync: string => promise<unit> = "setBackgroundColorAsync"
