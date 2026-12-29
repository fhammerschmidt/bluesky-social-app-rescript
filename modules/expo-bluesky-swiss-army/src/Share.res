// Construct the existing Error at its call site to retain the development caller diagnostic.
@module("./NotImplemented") @new
external unsupportedWithParams: 'a => JsError.t = "NotImplementedError"

let isAvailable = false
let shareText = text => JsExn.throw(unsupportedWithParams({"text": text}))
let getInstalledPackages = _packages => Promise.resolve(Null.null)

let shareTextToPackage = (text, packageName) =>
  JsExn.throw(unsupportedWithParams({"text": text, "packageName": packageName}))
