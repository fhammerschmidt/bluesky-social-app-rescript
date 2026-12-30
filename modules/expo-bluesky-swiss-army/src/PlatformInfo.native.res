type nativeModule

@module("expo-modules-core")
external requireNativeModule: string => nativeModule = "requireNativeModule"

@send external reducedMotion: nativeModule => bool = "getIsReducedMotionEnabled"
@send external audioActive: (nativeModule, bool) => unknown = "setAudioActive"

@send
external audioCategory: (nativeModule, SwissArmyTypes.audioCategory) => unknown = "setAudioCategory"

let nativeModule = requireNativeModule("ExpoPlatformInfo")
let getIsReducedMotionEnabled = () => nativeModule->reducedMotion

let setAudioActive = active =>
  if Bindings.NativeApi.Platform.os === #ios {
    nativeModule->audioActive(active)->ignore
  }

let setAudioCategory = category =>
  if Bindings.NativeApi.Platform.os === #ios {
    nativeModule->audioCategory(category)->ignore
  }
