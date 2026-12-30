// Construct the existing Error at its call site to retain the development caller diagnostic.
@module("./NotImplemented") @new external unsupported: unit => JsError.t = "NotImplementedError"

@module("./NotImplemented") @new
external unsupportedWithParams: 'a => JsError.t = "NotImplementedError"

let getIsReducedMotionEnabled = () => JsExn.throw(unsupported())
let setAudioActive = active => JsExn.throw(unsupportedWithParams({"active": active}))

let setAudioCategory = audioCategory =>
  JsExn.throw(unsupportedWithParams({"audioCategory": audioCategory}))
