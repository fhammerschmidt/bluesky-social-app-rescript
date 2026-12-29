type haptics = {dragStart: unit => unit, selection: unit => unit}
@module("#/lib/haptics/Haptics") external useHaptics: unit => haptics = "useHaptics"
@module("#/env") external isIos: bool = "IS_IOS"
@get external black: RescriptUi.palette => string = "black"
