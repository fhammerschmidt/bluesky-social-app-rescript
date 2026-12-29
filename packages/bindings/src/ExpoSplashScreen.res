@module("expo-splash-screen") external hideAsync: unit => promise<unit> = "hideAsync"

@module("expo-splash-screen")
external preventAutoHideAsync: unit => promise<option<bool>> = "preventAutoHideAsync"
