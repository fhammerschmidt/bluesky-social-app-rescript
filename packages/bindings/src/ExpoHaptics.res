type impact = [#light | #medium | #heavy | #soft | #rigid]
type notification = [#success | #warning | #error]

type android = [
  | #confirm
  | #reject
  | #"gesture-start"
  | #"gesture-end"
  | #"toggle-on"
  | #"toggle-off"
  | #"clock-tick"
  | #"context-click"
  | #"drag-start"
  | #"keyboard-tap"
  | #"keyboard-press"
  | #"keyboard-release"
  | #"long-press"
  | #"virtual-key"
  | #"virtual-key-release"
  | #"no-haptics"
  | #"segment-tick"
  | #"segment-frequent-tick"
  | #"text-handle-move"
]

@module("expo-haptics") external impactAsync: impact => promise<unit> = "impactAsync"

@module("expo-haptics")
external notificationAsync: notification => promise<unit> = "notificationAsync"

@module("expo-haptics") external selectionAsync: unit => promise<unit> = "selectionAsync"

@module("expo-haptics")
external performAndroidHapticsAsync: android => promise<unit> = "performAndroidHapticsAsync"

@module("expo-haptics") external androidHaptics: dict<android> = "AndroidHaptics"
