module Keyboard = {
  type coordinates = {height: float, width: float, screenX: float, screenY: float}
  type event = {endCoordinates: coordinates}

  type eventName = [
    | #keyboardDidShow
    | #keyboardDidHide
    | #keyboardWillShow
    | #keyboardWillHide
    | #keyboardWillChangeFrame
    | #keyboardDidChangeFrame
  ]

  type subscription

  @module("react-native") @scope("Keyboard") @return(nullable)
  external metrics: unit => option<coordinates> = "metrics"

  @module("react-native") @scope("Keyboard")
  external addListener: (eventName, event => 'result) => subscription = "addListener"

  @send external remove: subscription => unit = "remove"

  @module("react-native") @scope("Keyboard") external dismiss: unit => unit = "dismiss"
  @module("react-native") @scope("Keyboard") external isVisible: unit => bool = "isVisible"
}

module Platform = {
  type os = [#ios | #android | #macos | #windows | #web | #native]
  @module("react-native") @scope("Platform") external os: os = "OS"
  type choices<'a> = {ios: 'a, android: 'a, @as("default") defaultValue: 'a}
  @module("react-native") @scope("Platform") external select: choices<'a> => 'a = "select"
}

module LayoutAnimation = {
  type preset

  @module("react-native") @scope(("LayoutAnimation", "Presets"))
  external easeInEaseOut: preset = "easeInEaseOut"

  @module("react-native") @scope(("LayoutAnimation", "Presets"))
  external linear: preset = "linear"

  @module("react-native") @scope("LayoutAnimation")
  external configureNext: preset => unit = "configureNext"

  type springUpdate = {@as("type") kind: [#spring], springDamping: float}
  type springConfig = {duration: float, update: springUpdate}

  @module("react-native") @scope("LayoutAnimation")
  external configureNextSpring: springConfig => unit = "configureNext"
}

module StyleSheet = {
  type sheet = {hairlineWidth: float}
  @module("react-native") external value: sheet = "StyleSheet"

  @module("react-native") @scope("StyleSheet")
  external absoluteFill: NativeStyle.t = "absoluteFill"

  @module("react-native") @scope("StyleSheet") @return(nullable)
  external flatten: NativeStyle.t => option<dict<unknown>> = "flatten"

  @module("react-native") @scope("StyleSheet") @return(nullable)
  external flattenCss: NativeStyle.t => option<JsxDOMStyle.t> = "flatten"

  // RN StyleSheet.create returns the same named style-record shape.
  @module("react-native") @scope("StyleSheet") external create: 'styles => 'styles = "create"
}

module BackHandler = {
  type subscription

  @module("react-native") @scope("BackHandler")
  external addHardwareBackListener: (@as("hardwareBackPress") _, unit => bool) => subscription =
    "addEventListener"

  @send external remove: subscription => unit = "remove"
}

module Linking = {
  type extra = {key: string, value: string}

  @module("react-native") @scope("Linking")
  external sendIntent: (string, array<extra>) => promise<unit> = "sendIntent"

  @module("react-native") @scope("Linking")
  external openSettings: unit => promise<unit> = "openSettings"

  @module("react-native") @scope("Linking")
  external canOpenURL: string => promise<bool> = "canOpenURL"

  @module("react-native") @scope("Linking") external openURL: string => promise<unknown> = "openURL"
}

@module("react-native") @scope("Platform") external platformVersion: unknown = "Version"

module Alert = {
  @module("react-native") @scope("Alert") external message: (string, string) => unit = "alert"
  type button = {text: string, style: [#cancel | #default | #destructive], onPress?: unit => unit}

  @module("react-native") @scope("Alert")
  external alert: (string, string, array<button>) => unit = "alert"

  type asyncButton = {
    text: string,
    style: [#cancel | #default | #destructive],
    onPress?: unit => promise<unit>,
  }

  @module("react-native") @scope("Alert")
  external alertAsync: (string, string, array<asyncButton>) => unit = "alert"

  type promptButton = {
    text: string,
    style: [#cancel | #default],
    onPress?: Nullable.t<string> => unit,
  }

  @module("react-native") @scope("Alert")
  external prompt: (string, string, array<promptButton>, [#"plain-text"], option<string>) => unit =
    "prompt"
}

@module("react-native") @scope("StyleSheet")
external flattenStyle: NativeStyle.t => NativeStyle.t = "flatten"

@module("react-native") @scope("AccessibilityInfo")
external announceForAccessibility: string => unit = "announceForAccessibility"

type accessibilityAnnouncementOptions = {queue: bool}

@module("react-native") @scope("AccessibilityInfo")
external announceForAccessibilityWithOptions: (string, accessibilityAnnouncementOptions) => unit =
  "announceForAccessibilityWithOptions"

module Image = {
  type asset
  type resolvedAsset = {uri: string}

  @module("react-native") @scope("Image")
  external resolveAssetSource: asset => resolvedAsset = "resolveAssetSource"

  @module("react-native") @scope("Image")
  external getSize: (string, (float, float) => unit, unknown => unit) => unit = "getSize"
}

@module("react-native") @scope("PixelRatio") external pixelRatio: unit => float = "get"
@val external requestIdleCallback: (unit => unit) => float = "requestIdleCallback"

module AppState = {
  type status = [#active | #background | #inactive | #unknown | #extension]

  @module("react-native") @scope("AppState")
  external currentState: Nullable.t<status> = "currentState"

  type subscription

  @module("react-native") @scope("AppState")
  external addChangeListener: (@as("change") _, status => unit) => subscription = "addEventListener"

  @module("react-native") @scope("AppState")
  external addAsyncChangeListener: (@as("change") _, status => promise<unit>) => subscription =
    "addEventListener"

  @send external remove: subscription => unit = "remove"
}

@module("react-native") @scope("PixelRatio")
external roundToNearestPixel: float => float = "roundToNearestPixel"

@val external cancelIdleCallback: float => unit = "cancelIdleCallback"

@module("react-native")
external useColorScheme: unit => Nullable.t<[#light | #dark]> = "useColorScheme"

module Accessibility = {
  @module("react-native") @scope("AccessibilityInfo")
  external setAccessibilityFocus: float => unit = "setAccessibilityFocus"

  @module("react-native") @scope("AccessibilityInfo")
  external isReduceMotionEnabled: unit => promise<bool> = "isReduceMotionEnabled"

  type subscription

  @module("react-native") @scope("AccessibilityInfo")
  external addReduceMotionChangedListener: (
    @as("reduceMotionChanged") _,
    bool => unit,
  ) => subscription = "addEventListener"

  @module("react-native") @scope("AccessibilityInfo")
  external addScreenReaderChangedListener: (
    @as("screenReaderChanged") _,
    bool => unit,
  ) => subscription = "addEventListener"

  @module("react-native") @scope("AccessibilityInfo")
  external isScreenReaderEnabled: unit => promise<bool> = "isScreenReaderEnabled"

  @send external remove: subscription => unit = "remove"
}

// Match React Native's Fabric detection on the native global.
@val @scope("global") external nativeFabricUIManager: Nullable.t<unknown> = "nativeFabricUIManager"
