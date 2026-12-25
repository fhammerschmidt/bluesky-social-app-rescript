let ensureNative: unit => unit
let save: string => promise<unit>
let requestWriteOnly: bool => promise<ExpoMediaLibrary.permissionResponse>
let showSaved: (Lingui.descriptor => string) => unit
let showDenied: (Lingui.descriptor => string) => unit
let showFailure: (Lingui.descriptor => string, JsPromise.reason) => unit
