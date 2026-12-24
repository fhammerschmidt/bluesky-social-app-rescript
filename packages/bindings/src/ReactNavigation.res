@module("@react-navigation/native") external useIsFocused: unit => bool = "useIsFocused"

@module("@react-navigation/native")
external useFocusEffect: (unit => unit) => unit = "useFocusEffect"

@module("@react-navigation/native")
external useFocusEffectCleanup: (unit => unit => unit) => unit = "useFocusEffect"

type navigation
@send external replace: (navigation, string) => unit = "replace"
