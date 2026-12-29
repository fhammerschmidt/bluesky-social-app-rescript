type insets = {bottom: float, top: float, left: float, right: float}
@module("react-native-safe-area-context") external useInsets: unit => insets = "useSafeAreaInsets"
type props = {style: NativeStyle.t, children: React.element}
@module("react-native-safe-area-context") external make: React.component<props> = "SafeAreaView"

module Edged = {
  type props = {edges: array<[#left | #top | #right | #bottom]>, children: React.element}
  @module("react-native-safe-area-context") external make: React.component<props> = "SafeAreaView"
}

type frame = {x: float, y: float, width: float, height: float}
@module("react-native-safe-area-context") external useFrame: unit => frame = "useSafeAreaFrame"

module Provider = {
  type props = {children: React.element}

  @module("react-native-safe-area-context")
  external make: React.component<props> = "SafeAreaProvider"
}
