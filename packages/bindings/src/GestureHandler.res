// The native gesture and event objects are the SDK's own references.
type panGesture
type panEvent = {translationX: float}

type panConfig = {
  enabled: bool,
  activeOffsetX: array<float>,
  failOffsetY: array<float>,
  onUpdate: panEvent => unit,
  onDeactivate: unit => unit,
  onFinalize: unit => unit,
}

@module("react-native-gesture-handler")
external usePanGesture: panConfig => panGesture = "usePanGesture"
