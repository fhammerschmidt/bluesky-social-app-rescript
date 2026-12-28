@module("react-native")
external batch: (unit => unit, option<unit>) => unit = "unstable_batchedUpdates"

let batchedUpdates = fn => batch(fn, None)
