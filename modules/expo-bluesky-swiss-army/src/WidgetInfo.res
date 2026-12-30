// Construct the existing Error at its call site to retain the development caller diagnostic.
@module("./NotImplemented") @new
external unsupportedWithParams: 'a => JsError.t = "NotImplementedError"

let isInstalled = kind => JsExn.throw(unsupportedWithParams({"kind": kind}))
