type nativeModule
@module("expo") external requireNativeModule: string => nativeModule = "requireNativeModule"

@send
external googlePlayInfo: nativeModule => promise<Null.t<SwissArmyTypes.googlePlayReferrer>> =
  "getGooglePlayReferrerInfoAsync"

@send
external referrerInfo: nativeModule => promise<Null.t<SwissArmyTypes.referrer>> = "getReferrerInfo"

let nativeModule = requireNativeModule("ExpoBlueskyReferrer")
let rawNativeModule = Some(Bindings.JsValue.toUnknown(nativeModule))
let getGooglePlayReferrerInfoAsync = () => nativeModule->googlePlayInfo
let getReferrerInfo = () => nativeModule->referrerInfo
