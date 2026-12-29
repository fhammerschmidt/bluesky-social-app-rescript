@module("@atproto/lex") @instanceOf("XrpcResponseError")
type responseError

@module("@atproto/lex") @instanceOf("XrpcFetchError")
type fetchError

@get external status: responseError => int = "status"
@get external message: responseError => string = "message"

// Native promises may reject with any JS value. Only a genuine XRPC response
// has an HTTP status; transport failures are a different SDK class.
@unboxed
type reason =
  | Response(responseError)
  | Fetch(fetchError)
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

@get external code: responseError => string = "error"

// The SDK compares method schemas by NSID and checks declared response codes.
type methodSchema = {nsid: string}
@get external methodSchema: responseError => methodSchema = "method"

@module("@atproto/lex")
external getMain: Client.method<'request, 'result> => methodSchema = "getMain"

@send external matchesSchemaErrors: responseError => bool = "matchesSchemaErrors"

let matchMethodError = (reason, method) =>
  switch fromRaw(reason) {
  | Response(error)
    if methodSchema(error).nsid === getMain(method).nsid && matchesSchemaErrors(error) =>
    Some(code(error))
  | _ => None
  }

@module("@atproto/lex") @instanceOf("LexError")
type lexError

@module("@atproto/lex") @instanceOf("XrpcError")
type xrpcError

// Base-class tests preserve actual SDK subclass identity. The fallback covers
// every other JavaScript rejection value, including ordinary Error objects.
@unboxed
type otherReason =
  | OtherObject(dict<unknown>)
  | OtherString(string)
  | OtherNumber(float)
  | OtherBoolean(bool)
  | OtherBigInt(bigint)
  | OtherSymbol(Symbol.t)
  | OtherFunction(unit => unknown)
  | @as(null) OtherNull
  | @as(undefined) OtherUndefined

@unboxed type lexReason = Lex(lexError) | ...otherReason
@unboxed type xrpcReason = Xrpc(xrpcError) | ...otherReason
external lexReason: unknown => lexReason = "%identity"
external xrpcReason: unknown => xrpcReason = "%identity"
@get external lexCode: lexError => string = "error"
@get external lexMessage: lexError => string = "message"
@get external xrpcCode: xrpcError => string = "error"
@get external xrpcMessage: xrpcError => string = "message"
@send external shouldRetry: xrpcError => bool = "shouldRetry"
