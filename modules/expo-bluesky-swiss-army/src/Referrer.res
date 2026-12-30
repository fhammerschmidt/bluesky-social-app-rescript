// Construct the existing Error at its call site to retain the development caller diagnostic.
@module("./NotImplemented") @new external unsupported: unit => JsError.t = "NotImplementedError"

let rawNativeModule = None

let getGooglePlayReferrerInfoAsync = () => JsExn.throw(unsupported())
let getReferrerInfo = () => JsExn.throw(unsupported())
