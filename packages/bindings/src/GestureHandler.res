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

type dragEvent = {translationX: float, translationY: float}
type touch = {x: float}
type touchEvent = {changedTouches: array<touch>, handlerTag: float}

type dragPanConfig = {
  manualActivation?: bool,
  activateAfterLongPress?: float,
  onTouchesDown?: touchEvent => unit,
  onTouchesMove?: touchEvent => unit,
  onActivate: unit => unit,
  onUpdate: dragEvent => unit,
  onFinalize: unit => unit,
}

@module("react-native-gesture-handler")
external useDragPanGesture: dragPanConfig => panGesture = "usePanGesture"

@module("react-native-gesture-handler")
external useCompetingGestures: (panGesture, panGesture) => panGesture = "useCompetingGestures"

type stateManager
@module("react-native-gesture-handler") external stateManager: stateManager = "GestureStateManager"
@send external fail: (stateManager, float) => unit = "fail"
@send external activate: (stateManager, float) => unit = "activate"

module Detector = {
  type props = {gesture: panGesture, children: React.element}
  @module("react-native-gesture-handler") external make: React.component<props> = "GestureDetector"
}
