// Minimal temporary native component binding for the app's RN0.88 runtime.
// The published 0.88 ReScript wrapper is not compatible with this v13 preview.
type props = {style?: NativeStyle.t, children?: React.element}
@module("react-native") external make: React.component<props> = "View"
