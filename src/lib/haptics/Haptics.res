type iosHaptic = [ExpoHaptics.impact | ExpoHaptics.notification | #selection]
type androidHaptic = ExpoHaptics.android
type haptic = {ios?: iosHaptic, android?: androidHaptic}

let resolveAndroidHaptic = Android.resolveAndroidHaptic

let playIos = (haptic: iosHaptic) =>
  switch haptic {
  | #selection => ExpoHaptics.selectionAsync()
  | (#success | #warning | #error) as notification => ExpoHaptics.notificationAsync(notification)
  | (#light | #medium | #heavy | #soft | #rigid) as impact => ExpoHaptics.impactAsync(impact)
  }

let playAndroid = haptic =>
  switch Android.resolveAndroidHaptic(haptic, None) {
  | Null.Value(resolved) => ExpoHaptics.performAndroidHapticsAsync(resolved)
  | Null => Promise.resolve()
  }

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

let \"HAPTIC_INTENTS": intents = {
  tap: {ios: #light, android: #"context-click"},
  confirm: {ios: #medium, android: #confirm},
  longPress: {ios: #heavy, android: #"long-press"},
  toggleOn: {ios: #light, android: #"toggle-on"},
  toggleOff: {ios: #light, android: #"toggle-off"},
  selection: {ios: #light, android: #"segment-tick"},
  // TODO: use gesture-threshold-activate once Expo Haptics exposes it.
  threshold: {ios: #medium, android: #"context-click"},
  dragStart: {ios: #medium, android: #"drag-start"},
  success: {ios: #success, android: #confirm},
  error: {ios: #error, android: #reject},
}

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

let noop = _ => ()

let useHaptics = (): t => {
  let disabled = DisableHaptics.useHapticsDisabled() || AppEnv.isWeb
  let play = ({?ios, ?android}: haptic) => {
    if !disabled {
      switch (AppEnv.isIos, ios, AppEnv.isAndroid, android) {
      | (true, Some(ios), _, _) => playIos(ios)->JsPromise.catchRaw(noop)->ignore
      | (_, _, true, Some(android)) => playAndroid(android)->JsPromise.catchRaw(noop)->ignore
      | _ => ()
      }
    }
  }
  let intents = \"HAPTIC_INTENTS"
  {
    tap: () => play(intents.tap),
    confirm: () => play(intents.confirm),
    longPress: () => play(intents.longPress),
    toggle: on => play(on ? intents.toggleOn : intents.toggleOff),
    selection: () => play(intents.selection),
    threshold: () => play(intents.threshold),
    dragStart: () => play(intents.dragStart),
    success: () => play(intents.success),
    error: () => play(intents.error),
    platform: play,
  }
}
