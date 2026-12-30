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
