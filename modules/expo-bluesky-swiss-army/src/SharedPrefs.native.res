type nativeModule

@module("expo-modules-core")
external requireNativeModule: string => nativeModule = "requireNativeModule"

@send external setText: (nativeModule, string, string) => unknown = "setString"
@send external setNumber: (nativeModule, string, float) => unknown = "setNumber"
@send external setBool: (nativeModule, string, bool) => unknown = "setBool"
@send external remove: (nativeModule, string) => unknown = "removeValue"
@send @return(nullable) external readString: (nativeModule, string) => option<string> = "getString"
@send @return(nullable) external readNumber: (nativeModule, string) => option<float> = "getNumber"
@send @return(nullable) external readBool: (nativeModule, string) => option<bool> = "getBool"
@send external add: (nativeModule, string, string) => unknown = "addToSet"
@send external removeSet: (nativeModule, string, string) => unknown = "removeFromSet"
@send external contains: (nativeModule, string, string) => bool = "setContains"

let nativeModule = requireNativeModule("ExpoBlueskySharedPrefs")

// Expo SDK 58 requires separate native argument types.
let setValue = (key, value: SwissArmyTypes.preferenceValue) =>
  switch Type.Classify.classify(value) {
  | Type.Classify.String(value) => nativeModule->setText(key, value)
  | Number(value) => nativeModule->setNumber(key, value)
  | Bool(value) => nativeModule->setBool(key, value)
  | _ => nativeModule->remove(key)
  }

let removeValue = key => nativeModule->remove(key)
let getString = key => nativeModule->readString(key)
let getNumber = key => nativeModule->readNumber(key)
let getBool = key => nativeModule->readBool(key)
let addToSet = (key, value) => nativeModule->add(key, value)
let removeFromSet = (key, value) => nativeModule->removeSet(key, value)
let setContains = (key, value) => nativeModule->contains(key, value)
