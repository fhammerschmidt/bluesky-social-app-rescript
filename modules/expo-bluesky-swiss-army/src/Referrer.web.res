// Construct the existing Error at its call site to retain the development caller diagnostic.
@module("./NotImplemented") @new external unsupported: unit => JsError.t = "NotImplementedError"

let rawNativeModule = None

type document = {referrer: string}
@val external document: Nullable.t<document> = "document"

let getGooglePlayReferrerInfoAsync = () => JsExn.throw(unsupported())

let getReferrerInfoSync = (): option<SwissArmyTypes.referrer> => {
  if Bindings.NativeApi.Platform.os !== "web" || document->Type.typeof === #undefined {
    None
  } else {
    switch document {
    | Nullable.Value(document) if Bindings.JsValue.isTruthy(document.referrer) =>
      try {
        let url = Bindings.Url.make(document.referrer)
        let hostname = url->Bindings.Url.hostname
        hostname !== "bsky.app" ? Some({referrer: url->Bindings.Url.href, hostname}) : None
      } catch {
      | _ =>
        Bindings.JsValue.consoleErrorMessage("Failed to parse referrer URL")
        None
      }
    | _ => None
    }
  }
}

let getReferrerInfo = () => Promise.resolve(getReferrerInfoSync()->Null.fromOption)
