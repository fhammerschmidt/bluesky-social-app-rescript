type t
type constructor
@val @scope("Intl") external constructor: option<constructor> = "DisplayNames"
let available = () => JsValue.isTruthy(constructor)

type options = {
  @as("type") kind: [#language | #region],
  fallback: [#none],
  languageDisplay?: [#standard],
}

@new @scope("Intl") external make: (array<string>, options) => t = "DisplayNames"
@send external nameFor: (t, string) => option<string> = "of"

// A raw JavaScript catch must discriminate actual RangeError instances, not
// the mutable name property or a normalized ReScript exception.
module ErrorView = {
  @@warning("-37") // Constructors come from native JS, never from ReScript.
  @instanceOf("RangeError") type rangeError = private JsError.t

  @unboxed
  type reason =
    | RangeError(rangeError)
    | Object(dict<unknown>)
    | String(string)
    | Number(float)
    | Boolean(bool)
    | BigInt(bigint)
    | Symbol(Symbol.t)
    | Function(unit => unknown)
    | @as(null) Null
    | @as(undefined) Undefined

  external reasonView: JsPromise.reason => reason = "%identity"

  let isRangeError = error =>
    switch reasonView(error) {
    | RangeError(_) => true
    | _ => false
    }
}

let isRangeError = ErrorView.isRangeError
