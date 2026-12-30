type effect = [#clear | #regular | #none]
type colorScheme = [#auto | #light | #dark]

@unboxed
type effectStyle =
  | @as("clear") Clear
  | @as("regular") Regular
  | @as("none") None
  | Config({style: effect, animate?: bool, animationDuration?: float})

@module("expo-glass-effect")
external isLiquidGlassAvailable: unit => bool = "isLiquidGlassAvailable"

@module("expo-glass-effect")
external isGlassEffectAPIAvailable: unit => bool = "isGlassEffectAPIAvailable"

// Genuine open React Native view forwarding: GlassView accepts ViewProps in
// addition to the declared glass-specific properties.
@module("expo-glass-effect") external raw: React.component<dict<unknown>> = "GlassView"
