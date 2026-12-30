let \"FALLBACK_ANDROID" = "Android"
let \"FALLBACK_IOS" = "iOS"
let \"FALLBACK_WEB" = "Web"

let getDeviceName = () => {
  let deviceName = ExpoDevice.deviceName->Nullable.toOption->Option.filter(JsValue.isTruthy)
  if AppEnv.isAndroid {
    deviceName->Option.getOr(\"FALLBACK_ANDROID")
  } else if AppEnv.isIos {
    deviceName->Option.getOr(\"FALLBACK_IOS")
  } else {
    \"FALLBACK_WEB"
  }
}
