type androidHaptic = ExpoHaptics.android
type compatibility = {minApi: float, fallback: option<androidHaptic>}

// Match AOSP effects where a newer constant is unavailable. OEM haptics
// can differ; no equivalent means no vibration.
let compatibility = (haptic: androidHaptic) =>
  switch haptic {
  | #"segment-tick" | #"toggle-on" => Some({minApi: 34., fallback: Some(#"context-click")})
  | #"gesture-end" => Some({minApi: 30., fallback: Some(#"context-click")})
  | #"virtual-key-release" => Some({minApi: 27., fallback: Some(#"context-click")})
  | #"segment-frequent-tick" | #"toggle-off" => Some({minApi: 34., fallback: Some(#"clock-tick")})
  | #"text-handle-move" => Some({minApi: 27., fallback: Some(#"clock-tick")})
  | #confirm | #"gesture-start" => Some({minApi: 30., fallback: Some(#"virtual-key")})
  | #"drag-start" => Some({minApi: 34., fallback: Some(#"long-press")})
  // No equivalent older double-click effect; use the heavy-click fallback.
  | #reject => Some({minApi: 30., fallback: Some(#"long-press")})
  | #"keyboard-press" => Some({minApi: 27., fallback: Some(#"keyboard-tap")})
  | #"keyboard-release" => Some({minApi: 27., fallback: None})
  | #"no-haptics" => Some({minApi: 34., fallback: None})
  | _ => None
  }

let rec resolve = (haptic, apiLevel) =>
  switch compatibility(haptic) {
  | Some({minApi, fallback}) if !(apiLevel >= minApi) =>
    switch fallback {
    | Some(fallback) => resolve(fallback, apiLevel)
    | None => Null.null
    }
  | _ => Null.Value(haptic)
  }

let resolveAndroidHaptic = (haptic, apiLevel) =>
  resolve(haptic, apiLevel->Option.getOr(AppEnv.androidApiLevel))
