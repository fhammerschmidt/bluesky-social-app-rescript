// Construct the existing Error at its call site to retain the development caller diagnostic.
@module("./NotImplemented") @new
external unsupportedWithParams: 'a => JsError.t = "NotImplementedError"

type window
@val external window: window = "window"
type mediaQuery = {matches: bool}
@val @scope("window") external matchMedia: string => mediaQuery = "matchMedia"

let getIsReducedMotionEnabled = () =>
  window->Type.typeof === #undefined
    ? false
    : matchMedia("(prefers-reduced-motion: reduce)").matches

let setAudioActive = active => JsExn.throw(unsupportedWithParams({"active": active}))

let setAudioCategory = audioCategory =>
  JsExn.throw(unsupportedWithParams({"audioCategory": audioCategory}))
