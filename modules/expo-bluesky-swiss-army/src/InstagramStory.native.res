type nativeModule

@module("expo-modules-core")
external requireOptionalNativeModule: string => Nullable.t<nativeModule> =
  "requireOptionalNativeModule"

@send external available: nativeModule => promise<Nullable.t<bool>> = "isAvailable"

@send
external shareNative: (nativeModule, SwissArmyTypes.instagramStoryOptions) => promise<unit> =
  "share"

// Older OTA binaries may not yet include this native module.
let nativeModule = requireOptionalNativeModule("ExpoBlueskyInstagramStory")

let isAvailable = async () => {
  let result = await (
    switch nativeModule {
    | Nullable.Value(native) => native->available
    | _ => Promise.resolve(Nullable.undefined)
    }
  )
  result->Nullable.toOption->Option.getOr(false)
}

let share = options =>
  switch nativeModule {
  | Nullable.Value(native) => native->shareNative(options)
  | _ => Bindings.JsPromise.rejectError(JsError.make("ExpoBlueskyInstagramStory is not available"))
  }
