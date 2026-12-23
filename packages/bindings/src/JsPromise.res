// A native Promise may reject with any JavaScript value, not just an exn.
@unboxed
type reason =
  | Error(JsError.t)
  | Object(dict<unknown>)
  | String(string)
  | Number(float)
  | Boolean(bool)
  | BigInt(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

@send external catchRaw: (promise<'a>, reason => unit) => promise<unknown> = "catch"
@val external stringify: reason => string = "String"

let errorMessage = reason =>
  switch reason {
  | Error(error) => JsError.message(error)
  | _ => stringify(reason)
  }
