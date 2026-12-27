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

@module("@atproto/lex-password-session") @instanceOf("PasswordSession")
type t

// Parameterized host Fetch types allow browser/React Native consumers to use
// their own existing Request/Response bindings without SDK coupling.
type resumeOptions<'input, 'init, 'response> = {
  fetch: ('input, option<'init>) => promise<'response>,
}

@module("@atproto/lex-password-session") @scope("PasswordSession")
external resume: (data, resumeOptions<'input, 'init, 'response>) => promise<t> = "resume"

@get external data: t => data = "session"

@get external did: t => string = "did"
@send external fetchHandler: (t, string, 'init) => promise<'response> = "fetchHandler"
external asAgent: t => Client.Factory.agentInput<'init, 'response> = "%identity"
