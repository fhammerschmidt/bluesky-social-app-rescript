type event = {progress: float}
type handler = {onEnd: event => unit}

@module("react-native-keyboard-controller")
external useHandler: handler => unit = "useKeyboardHandler"

type animation = {progress: Reanimated.sharedValue<float>}

@module("react-native-keyboard-controller")
external useAnimation: unit => animation = "useReanimatedKeyboardAnimation"
