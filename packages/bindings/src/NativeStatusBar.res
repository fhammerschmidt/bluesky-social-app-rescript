type entry
type stackProps = {barStyle: [#"light-content" | #"dark-content"], animated: bool}

@module("react-native") @scope("StatusBar")
external pushStackEntry: stackProps => entry = "pushStackEntry"

@module("react-native") @scope("StatusBar") external popStackEntry: entry => unit = "popStackEntry"
