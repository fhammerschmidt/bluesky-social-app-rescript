type navigator
type clipboard
type shareOptions = {url: string}
@val external navigator: navigator = "navigator"
@get external shareValue: navigator => unknown = "share"
@get external clipboard: navigator => clipboard = "clipboard"
@send external share: (navigator, shareOptions) => promise<unit> = "share"
@send external writeText: (clipboard, string) => promise<unit> = "writeText"

@val external navigatorNullable: Nullable.t<navigator> = "navigator"

let hasShareFunction = () =>
  switch navigatorNullable {
  | Nullable.Value(navigator) => typeof(shareValue(navigator)) == #function
  | _ => false
  }

module Rejection = {
  // The variants only classify existing native rejections, never construct them.
  @@warning("-37")

  @instanceOf("DOMException") type domException
  @get external domExceptionName: domException => string = "name"

  @unboxed
  type rejectionView =
    | DomException(domException)
    | Object(dict<unknown>)
    | String(string)
    | Number(float)
    | Boolean(bool)
    | BigInt(bigint)
    | Symbol(Symbol.t)
    | Function(unit => unknown)
    | @as(null) Null
    | @as(undefined) Undefined

  external rejectionView: JsPromise.reason => rejectionView = "%identity"

  let isNotAllowedError = reason =>
    switch rejectionView(reason) {
    | DomException(error) => domExceptionName(error) == "NotAllowedError"
    | _ => false
    }

  let isAbortError = reason =>
    switch rejectionView(reason) {
    | DomException(error) => domExceptionName(error) == "AbortError"
    | _ => false
    }
}

let isAbortError = Rejection.isAbortError
let isNotAllowedError = Rejection.isNotAllowedError

@val @scope("globalThis") external navigatorIfPresent: option<navigator> = "navigator"
@get external sendBeaconValue: navigator => unknown = "sendBeacon"
@send external sendBeacon: (navigator, string, BrowserMedia.blob) => bool = "sendBeacon"
