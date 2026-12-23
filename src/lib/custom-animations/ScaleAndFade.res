module Animated = Bindings.Reanimated
let timing = Animated.withTimingNoConfigValue

let \"ScaleAndFadeIn" =
  @directive("'worklet'") () => {
    Animated.animations: {opacity: timing(1.0), transform: [{scale: timing(1.0)}]},
    initialValues: {opacity: 0.0, transform: [{scale: 0.7}]},
  }

let \"ScaleAndFadeOut" =
  @directive("'worklet'") () => {
    Animated.animations: {opacity: timing(0.0), transform: [{scale: timing(0.7)}]},
    initialValues: {opacity: 1.0, transform: [{scale: 1.0}]},
  }
