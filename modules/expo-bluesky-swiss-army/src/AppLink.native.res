type nativeModule

@module("expo-modules-core")
external requireOptionalNativeModule: string => Nullable.t<nativeModule> =
  "requireOptionalNativeModule"

@send external tryOpenNative: (nativeModule, string) => Nullable.t<promise<bool>> = "tryOpen"

let nativeModule = requireOptionalNativeModule("ExpoBlueskyAppLink")

// A native async function returns false immediately if the module is absent,
// otherwise it adopts the native promise rather than explicitly awaiting it.
@unboxed type completion = Immediate(bool) | Pending(Bindings.JsPromise.nativePromise<bool>)
external nativePromise: promise<bool> => Bindings.JsPromise.nativePromise<bool> = "%identity"
external adopt: (string => promise<completion>) => string => promise<bool> = "%identity"

let tryOpen = adopt(async url =>
  switch nativeModule {
  | Nullable.Value(native) =>
    switch native->tryOpenNative(url) {
    | Nullable.Value(pending) => Pending(nativePromise(pending))
    | _ => Immediate(false)
    }
  | _ => Immediate(false)
  }
)
