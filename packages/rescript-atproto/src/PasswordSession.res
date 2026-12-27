@module("@atproto/lex-password-session") @instanceOf("LexAuthFactorError")
type authFactorError

@@warning("-37")

@unboxed
type reason =
  | AuthFactor(authFactorError)
  | Object(dict<unknown>)
  | String(string)
  | Number(float)
  | Boolean(bool)
  | BigInt(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

external fromRaw: unknown => reason = "%identity"

let isAuthFactorError = value =>
  switch fromRaw(value) {
  | AuthFactor(_) => true
  | _ => false
  }
