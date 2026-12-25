// React Native's own Animated API, distinct from Reanimated shared values.
type value

@new @module("react-native") @scope("Animated")
external value: float => value = "Value"

@send external setValue: (value, float) => unit = "setValue"
type animation
type timingConfig = {toValue: float, duration: float, useNativeDriver: bool}

@module("react-native") @scope("Animated")
external timing: (value, timingConfig) => animation = "timing"

@send external start: animation => unit = "start"
@send external stop: animation => unit = "stop"

type viewProps = {accessible: bool, style: NativeStyle.t}

@module("react-native") @scope("Animated")
external make: React.component<viewProps> = "View"
