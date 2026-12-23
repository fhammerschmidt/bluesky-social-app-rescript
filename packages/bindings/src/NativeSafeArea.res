type insets = {bottom: float, top: float}
@module("react-native-safe-area-context") external useInsets: unit => insets = "useSafeAreaInsets"
type props = {style: NativeStyle.t, children: React.element}
@module("react-native-safe-area-context") external make: React.component<props> = "SafeAreaView"
