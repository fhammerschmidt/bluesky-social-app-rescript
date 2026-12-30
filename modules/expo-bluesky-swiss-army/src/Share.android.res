type nativeModule

@module("expo")
external requireOptionalNativeModule: string => Nullable.t<nativeModule> =
  "requireOptionalNativeModule"

@send external share: (nativeModule, string) => promise<SwissArmyTypes.shareResult> = "shareText"

@get
external installedMethod: nativeModule => option<array<string> => promise<Null.t<array<string>>>> =
  "getInstalledPackages"

@send
external installed: (nativeModule, array<string>) => promise<Null.t<array<string>>> =
  "getInstalledPackages"

@get
external shareMethod: nativeModule => option<(string, string) => promise<unit>> =
  "shareTextToPackage"

@send external shareTo: (nativeModule, string, string) => promise<unit> = "shareTextToPackage"

// Old OTA binaries can lack this module or its later methods.
let nativeModule = requireOptionalNativeModule("ExpoBlueskyShare")
let isAvailable = Bindings.JsValue.isTruthy(nativeModule)

let shareText = text =>
  switch nativeModule {
  | Nullable.Value(native) => native->share(text)
  | _ => JsError.throwWithMessage("ExpoBlueskyShare is not available")
  }

let getInstalledPackages = async packages =>
  switch nativeModule {
  | Nullable.Value(native) if Bindings.JsValue.isTruthy(native->installedMethod) =>
    await native->installed(packages)
  | _ => Null.null
  }

let shareTextToPackage = (text, packageName) =>
  switch nativeModule {
  | Nullable.Value(native) if Bindings.JsValue.isTruthy(native->shareMethod) =>
    native->shareTo(text, packageName)
  | _ => JsError.throwWithMessage("ExpoBlueskyShare.shareTextToPackage is not available")
  }
