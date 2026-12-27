module FullWindowOverlay = {
  type props = {children: React.element, unstable_accessibilityContainerViewIsModal?: bool}
  @module("react-native-screens") external make: React.component<props> = "FullWindowOverlay"
}
