type t
type options = {id: string}
@module("react-native-mmkv") @new external make: options => t = "MMKV"
@send external getString: (t, string) => option<string> = "getString"
@send external set: (t, string, string) => unit = "set"
@send external delete: (t, string) => unit = "delete"
@send external clearAll: t => unit = "clearAll"

type subscription

@send
external addOnValueChangedListener: (t, string => unit) => subscription =
  "addOnValueChangedListener"

@send external removeListener: subscription => unit = "remove"
