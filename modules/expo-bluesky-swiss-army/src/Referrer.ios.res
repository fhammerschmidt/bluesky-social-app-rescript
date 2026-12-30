// Construct the existing Error at its call site to retain the development caller diagnostic.
@module("./NotImplemented") @new external unsupported: unit => JsError.t = "NotImplementedError"

let rawNativeModule = None

let getGooglePlayReferrerInfoAsync = () => JsExn.throw(unsupported())

let getReferrerInfoSync = (): option<SwissArmyTypes.referrer> =>
  switch SharedPrefs.getString("referrer") {
  | Some(referrer) if Bindings.JsValue.isTruthy(referrer) =>
    SharedPrefs.removeValue("referrer")->ignore
    let hostname = try {
      Bindings.Url.make(referrer)->Bindings.Url.hostname
    } catch {
    | _ => referrer
    }
    Some({referrer, hostname})
  | _ =>
    switch SharedPrefs.getString("referrerApp") {
    | Some(referrer) if Bindings.JsValue.isTruthy(referrer) =>
      SharedPrefs.removeValue("referrerApp")->ignore
      Some({referrer, hostname: referrer})
    | _ => None
    }
  }

// Preserve the same synchronous read/removal before the Promise is created.
let getReferrerInfo = () => Promise.resolve(getReferrerInfoSync()->Null.fromOption)
