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

type pinchGesture
type tapGesture
type composedGesture
type pinchEvent = {focalX: float, focalY: float, scale: float}
type tapEvent = {absoluteX: float, absoluteY: float}

type pinchConfig = {
  enabled: bool,
  onActivate: pinchEvent => unit,
  onUpdate: pinchEvent => unit,
  onDeactivate: unit => unit,
}

type multiPanConfig = {
  enabled: bool,
  averageTouches: bool,
  minPointers: float,
  onUpdate: dragEvent => unit,
  onDeactivate: unit => unit,
}

type tapConfig = {enabled?: bool, numberOfTaps?: float, onDeactivate: tapEvent => unit}

@module("react-native-gesture-handler")
external usePinchGesture: pinchConfig => pinchGesture = "usePinchGesture"

@module("react-native-gesture-handler")
external useMultiPanGesture: multiPanConfig => panGesture = "usePanGesture"

@module("react-native-gesture-handler")
external useTapGesture: tapConfig => tapGesture = "useTapGesture"

@module("react-native-gesture-handler")
external usePinchAndPan: (pinchGesture, panGesture) => composedGesture = "useSimultaneousGestures"

@module("react-native-gesture-handler")
external useExclusivePanTaps: (panGesture, tapGesture, tapGesture) => composedGesture =
  "useExclusiveGestures"

@module("react-native-gesture-handler")
external useExclusivePanAndTaps: (
  panGesture,
  composedGesture,
  tapGesture,
  tapGesture,
) => composedGesture = "useExclusiveGestures"

module ComposedDetector = {
  type props = {gesture: composedGesture, children: React.element}
  @module("react-native-gesture-handler") external make: React.component<props> = "GestureDetector"
}

type dismissEvent = {translationX: float, translationY: float, velocityY: float}

type dismissPanConfig = {
  enabled: bool,
  activeOffsetY: array<float>,
  failOffsetX: array<float>,
  maxPointers: float,
  onUpdate: dismissEvent => unit,
  onDeactivate: dismissEvent => unit,
}

@module("react-native-gesture-handler")
external useDismissPanGesture: dismissPanConfig => panGesture = "usePanGesture"

type sortablePanConfig = {
  onActivate: unit => unit,
  onUpdate: dragEvent => unit,
  onDeactivate: unit => unit,
  onFinalize: unit => unit,
}

@module("react-native-gesture-handler")
external useSortablePanGesture: sortablePanConfig => panGesture = "usePanGesture"

type nativeGesture

@module("react-native-gesture-handler")
external useNativeGesture: unit => nativeGesture = "useNativeGesture"

type horizontalPanEvent = {x: float}

type blockedHorizontalPanConfig = {
  block: nativeGesture,
  activeOffsetX: array<float>,
  failOffsetY: array<float>,
  onActivate: unit => unit,
  onUpdate: horizontalPanEvent => unit,
  onDeactivate: horizontalPanEvent => unit,
}

@module("react-native-gesture-handler")
external useBlockedHorizontalPan: blockedHorizontalPanConfig => panGesture = "usePanGesture"

module NativeDetector = {
  type props = {gesture: nativeGesture, children: React.element}
  @module("react-native-gesture-handler") external make: React.component<props> = "GestureDetector"
}

type nativeGestureFailure = {requireToFail: option<panGesture>}

@module("react-native-gesture-handler")
external useNativeGestureWithFailure: nativeGestureFailure => nativeGesture = "useNativeGesture"

module RootView = {
  type props = {style?: NativeStyle.t, children: React.element}

  @module("react-native-gesture-handler")
  external make: React.component<props> = "GestureHandlerRootView"
}

type nativeGestureBlock = {shouldCancelWhenOutside: bool, block: option<panGesture>}

@module("react-native-gesture-handler")
external useBlockedNativeGesture: nativeGestureBlock => nativeGesture = "useNativeGesture"

// Context menu uses an ordered exclusive tap/tap/pan group, then optionally
// races that group with the native swipe-to-reply pan.
type contextTapConfig = {
  numberOfTaps: float,
  cancelsTouchesInView?: bool,
  hitSlop?: NativeEvents.hitSlop,
  runOnJS: bool,
  onDeactivate: option<unit => unit>,
}

@module("react-native-gesture-handler")
external useContextTap: contextTapConfig => tapGesture = "useTapGesture"

type contextPanEvent = {absoluteX: float, absoluteY: float}

type contextPanConfig = {
  activateAfterLongPress: float,
  cancelsTouchesInView: bool,
  averageTouches: bool,
  onActivate: contextPanEvent => unit,
  onUpdate: contextPanEvent => unit,
  onDeactivate: unit => unit,
}

@module("react-native-gesture-handler")
external useContextPan: contextPanConfig => panGesture = "usePanGesture"

@module("react-native-gesture-handler")
external useExclusiveTapsPan: (tapGesture, tapGesture, panGesture) => composedGesture =
  "useExclusiveGestures"

// Both opaque native gesture objects implement RNGH's composable gesture ABI.
type composableGesture
external asComposablePan: panGesture => composableGesture = "%identity"
external asComposableGroup: composedGesture => composableGesture = "%identity"

@variadic @module("react-native-gesture-handler")
external useCompetingGroup: array<composableGesture> => composedGesture = "useCompetingGestures"

type panBeginEvent = {
  handlerTag: float,
  numberOfPointers: float,
  pointerType: int,
  x: float,
  y: float,
  absoluteX: float,
  absoluteY: float,
  stylusData: {
    tiltX: float,
    tiltY: float,
    azimuthAngle: float,
    altitudeAngle: float,
    pressure: float,
  },
}

type panActiveEvent = {
  ...panBeginEvent,
  changeX: float,
  changeY: float,
  translationX: float,
  translationY: float,
  velocityX: float,
  velocityY: float,
}

type panDeactivateEvent = {...panActiveEvent, canceled: bool}
type panFinalizeEvent = {...panBeginEvent, canceled: bool}

type globalPanConfig = {
  runOnJS: bool,
  enabled: bool,
  onBegin: panBeginEvent => unit,
  onUpdate: panActiveEvent => unit,
  onDeactivate: panDeactivateEvent => unit,
  onFinalize: panFinalizeEvent => unit,
}

@module("react-native-gesture-handler")
external useGlobalPan: globalPanConfig => panGesture = "usePanGesture"

// Native swipe action detector receives the final translation on deactivation.
type swipeActionPanConfig = {
  activeOffsetX: array<float>,
  failOffsetY: array<float>,
  onActivate: unit => unit,
  onUpdate: panEvent => unit,
  onDeactivate: panEvent => unit,
}

@module("react-native-gesture-handler")
external useSwipeActionPan: swipeActionPanConfig => panGesture = "usePanGesture"
