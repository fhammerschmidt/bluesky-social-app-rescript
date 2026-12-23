// Typed Reanimated values and component boundaries for the installed runtime.
type sharedValue<'a>
type derivedValue<'a>
type timingConfig = {duration: float}
type timingFn = (float, timingConfig) => float
type timingNoConfigFn = float => float
type sequenceFn = (float, float) => float
type interpolateFn = (float, array<float>, array<float>) => float
type clampFn = (float, float, float) => float
type interpolateColorFn = (float, array<float>, array<string>) => string

// Function-valued imports (rather than external calls) preserve a first-class
// reference when captured by an explicitly workletized callback. Capturing the
// whole module namespace would not match the original JS worklet closure.
@module("react-native-reanimated") external withTimingValue: timingFn = "withTiming"
@module("react-native-reanimated") external withTimingNoConfigValue: timingNoConfigFn = "withTiming"

@module("react-native-reanimated")
external interpolateColorValue: interpolateColorFn = "interpolateColor"

@module("react-native-reanimated") external withSequenceValue: sequenceFn = "withSequence"
@module("react-native-reanimated") external interpolateValue: interpolateFn = "interpolate"
@module("react-native-reanimated") external clampValue: clampFn = "clamp"
@module("react-native-reanimated") external useReducedMotion: unit => bool = "useReducedMotion"

@module("react-native-reanimated") external useSharedValue: 'a => sharedValue<'a> = "useSharedValue"

@module("react-native-reanimated")
external useDerivedValue: (unit => 'a) => derivedValue<'a> = "useDerivedValue"

@get external value: sharedValue<'a> => 'a = "value"
@send external get: sharedValue<'a> => 'a = "get"
@send external getDerived: derivedValue<'a> => 'a = "get"
@send external set: (sharedValue<'a>, 'a) => unit = "set"

@module("react-native-reanimated")
external useAnimatedStyle: (unit => NativeStyle.t) => NativeStyle.t = "useAnimatedStyle"

type builderSource
type builder
@module("react-native-reanimated") external fadeIn: builderSource = "FadeIn"
@module("react-native-reanimated") external fadeOut: builderSource = "FadeOut"
@module("react-native-reanimated") external linearTransition: builderSource = "LinearTransition"
@send external duration: (builderSource, float) => builder = "duration"

type scaleTransform = {scale: float}
type animationValues = {opacity: float, transform: array<scaleTransform>}
type layoutAnimation = {animations: animationValues, initialValues: animationValues}
type layoutWorklet = unit => layoutAnimation

module View = {
  type props = {
    style?: NativeStyle.t,
    pointerEvents?: [#none],
    layout?: builder,
    entering?: builder,
    exiting?: builder,
    children?: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

type pressableProps = {
  style: NativeStyle.t,
  entering: layoutWorklet,
  exiting: layoutWorklet,
  onPress: unit => unit,
  onPressIn: unit => unit,
  onPressOut: unit => unit,
  children: React.element,
}

type nativePressableProps
@module("react-native") external pressable: React.component<nativePressableProps> = "Pressable"

@module("react-native-reanimated") @scope("default")
external createAnimatedPressable: React.component<nativePressableProps> => React.component<
  pressableProps,
> = "createAnimatedComponent"

type insets = {bottom: float}

@module("react-native-safe-area-context")
external useSafeAreaInsets: unit => insets = "useSafeAreaInsets"

@module("react-native-worklets") external scheduleOnRN: (unit => unit) => unit = "scheduleOnRN"

type easing
type easingTimingConfig = {duration: float, easing: easing}
@module("react-native-reanimated") @scope("Easing") external back: float => easing = "back"
@module("react-native-reanimated") @scope("Easing") external out: easing => easing = "out"

@module("react-native-reanimated")
external withTimingEasing: (float, easingTimingConfig) => float = "withTiming"

@module("react-native-reanimated") external withDelay: (float, float) => float = "withDelay"

type extrapolationConfig = {extrapolateRight: string, extrapolateLeft: string}
type extrapolation = {@as("CLAMP") clamp: string}
type interpolateWithConfigFn = (float, array<float>, array<float>, extrapolationConfig) => float

@module("react-native-reanimated")
external interpolateWithConfigValue: interpolateWithConfigFn = "interpolate"

@module("react-native-reanimated") external extrapolation: extrapolation = "Extrapolation"
