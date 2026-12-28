type iosHaptic = [ExpoHaptics.impact | ExpoHaptics.notification | #selection]
type androidHaptic = ExpoHaptics.android
type haptic = {ios?: iosHaptic, android?: androidHaptic}

type intents = {
  tap: haptic,
  confirm: haptic,
  longPress: haptic,
  toggleOn: haptic,
  toggleOff: haptic,
  selection: haptic,
  threshold: haptic,
  dragStart: haptic,
  success: haptic,
  error: haptic,
}

/** Intent-based haptics, safe to destructure and schedule on RN. No-op on web or when disabled. */
type t = {
  tap: unit => unit,
  confirm: unit => unit,
  longPress: unit => unit,
  toggle: bool => unit,
  selection: unit => unit,
  threshold: unit => unit,
  dragStart: unit => unit,
  success: unit => unit,
  error: unit => unit,
  platform: haptic => unit,
}

let \"HAPTIC_INTENTS": intents
let resolveAndroidHaptic: (androidHaptic, option<float>) => Null.t<androidHaptic>
let useHaptics: unit => t
