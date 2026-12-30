// Construct the existing Error at its call site to retain the development caller diagnostic.
@module("./NotImplemented") @new
external unsupportedWithParams: 'a => JsError.t = "NotImplementedError"

let setValue = (key, value) => JsExn.throw(unsupportedWithParams({"key": key, "value": value}))
let removeValue = key => JsExn.throw(unsupportedWithParams({"key": key}))
let getString = key => JsExn.throw(unsupportedWithParams({"key": key}))
let getNumber = key => JsExn.throw(unsupportedWithParams({"key": key}))
let getBool = key => JsExn.throw(unsupportedWithParams({"key": key}))
let addToSet = (key, value) => JsExn.throw(unsupportedWithParams({"key": key, "value": value}))
let removeFromSet = (key, value) => JsExn.throw(unsupportedWithParams({"key": key, "value": value}))
let setContains = (key, value) => JsExn.throw(unsupportedWithParams({"key": key, "value": value}))
