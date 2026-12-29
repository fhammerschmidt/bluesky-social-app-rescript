type event = {progress: float}
type handler = {onEnd: event => unit}

@module("react-native-keyboard-controller")
external useHandler: handler => unit = "useKeyboardHandler"

type animation = {progress: Reanimated.sharedValue<float>, height: Reanimated.sharedValue<float>}

@module("react-native-keyboard-controller")
external useAnimation: unit => animation = "useReanimatedKeyboardAnimation"

module AvoidingView = {
  type props = {
    testID?: string,
    behavior: [#padding | #height],
    keyboardVerticalOffset?: float,
    automaticOffset: bool,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native-keyboard-controller")
  external make: React.component<props> = "KeyboardAvoidingView"
}

@module("react-native-keyboard-controller") @scope("KeyboardController")
external dismiss: unit => promise<unit> = "dismiss"

// Native scroll-host render props are open and passed through without copying.
@module("react-native-keyboard-controller")
external awareScrollView: React.component<dict<unknown>> = "KeyboardAwareScrollView"

module AwareScrollView = {
  type props = {
    style: NativeStyle.t,
    keyboardShouldPersistTaps?: [#handled],
    centerContent?: bool,
    children: React.element,
  }

  @module("react-native-keyboard-controller")
  external make: React.component<props> = "KeyboardAwareScrollView"
}

module PaddingView = {
  type props = {behavior: [#padding], keyboardVerticalOffset: float, children: React.element}

  @module("react-native-keyboard-controller")
  external make: React.component<props> = "KeyboardAvoidingView"
}

module GestureArea = {
  type props = {
    interpolator: [#ios],
    offset: float,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native-keyboard-controller")
  external make: React.component<props> = "KeyboardGestureArea"
}

// VirtualizedList passes a superset of native ScrollViewProps and clones the
// returned component with its scroll ref and children. The open native object
// must be forwarded, not rebuilt from a subset of known keys.
type scrollHostProps

@module("react-native-keyboard-controller")
external rawChatScrollView: React.component<dict<unknown>> = "KeyboardChatScrollView"

type hideSubscription

@module("react-native-keyboard-controller") @scope("KeyboardEvents")
external addDidHideListener: (@as("keyboardDidHide") _, unit => unit) => hideSubscription =
  "addListener"

@send external removeHideListener: hideSubscription => unit = "remove"

module Provider = {
  type props = {children: React.element, preload?: bool}

  @module("react-native-keyboard-controller")
  external make: React.component<props> = "KeyboardProvider"
}
