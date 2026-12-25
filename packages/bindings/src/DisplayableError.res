@module("./DisplayableErrorNative") @instanceOf("DisplayableError")
type t = private JsError.t

@module("./DisplayableErrorNative") @new external make: string => t = "DisplayableError"
@@warning("-37")

@unboxed
type reason =
  | DisplayableError(t)
  | Object(dict<unknown>)
  | String(string)
  | Number(float)
  | Boolean(bool)
  | BigInt(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined
