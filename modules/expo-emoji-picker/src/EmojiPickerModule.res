type nativeModule
@module("expo") external requireNativeModule: string => nativeModule = "requireNativeModule"
let nativeModule = requireNativeModule("EmojiPicker")
let default = nativeModule
