let ensureNative: unit => unit
let save: string => promise<unit>
let requestWriteOnly: bool => promise<Bindings.ExpoMediaLibrary.permissionResponse>
let showSaved: (Bindings.Lingui.descriptor => string) => unit
let showDenied: (Bindings.Lingui.descriptor => string) => unit
let showFailure: (Bindings.Lingui.descriptor => string, Bindings.JsPromise.reason) => unit
