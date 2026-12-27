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

// The session SDK's validated createSession output plus login service.
type data = {
  accessJwt: string,
  active?: bool,
  did: string,
  didDoc?: CommonWeb.didDocument,
  email?: string,
  emailAuthFactor?: bool,
  emailConfirmed?: bool,
  handle: string,
  refreshJwt: string,
  status?: string,
  service: string,
}

@module("@atproto/lex-password-session") @return(nullable)
external extractPdsEndpoint: option<CommonWeb.didDocument> => option<string> = "extractPdsEndpoint"
