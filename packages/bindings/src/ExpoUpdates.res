type checkStatus = {isAvailable: bool}
type reloadScreen
type reloadOptions = {reloadScreenOptions: reloadScreen}
@module("expo-updates") external isEnabled: bool = "isEnabled"

@module("expo-updates")
external checkForUpdateAsync: unit => promise<checkStatus> = "checkForUpdateAsync"

@module("expo-updates") external fetchUpdateAsync: unit => promise<unknown> = "fetchUpdateAsync"
@module("expo-updates") external reloadAsync: reloadOptions => promise<unit> = "reloadAsync"
