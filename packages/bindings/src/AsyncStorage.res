@module("@react-native-async-storage/async-storage") @scope("default")
external getItem: string => promise<Null.t<string>> = "getItem"

@module("@react-native-async-storage/async-storage") @scope("default")
external setItem: (string, string) => promise<unit> = "setItem"

@module("@react-native-async-storage/async-storage") @scope("default")
external removeItem: string => promise<unit> = "removeItem"
