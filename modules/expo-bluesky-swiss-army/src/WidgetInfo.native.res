type nativeModule

@module("expo-modules-core")
external requireNativeModule: string => nativeModule = "requireNativeModule"

@send external installed: (nativeModule, string) => promise<bool> = "isInstalled"
let nativeModule = requireNativeModule("ExpoBlueskyWidgetInfo")
let isInstalled = kind => nativeModule->installed(kind)
