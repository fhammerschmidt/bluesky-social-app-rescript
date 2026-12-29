module Error = RescriptAtproto.XrpcError

let isXrpcError = value =>
  switch Error.xrpcReason(value) {
  | Xrpc(_) => true
  | _ => false
  }

let getErrorStatus = value =>
  switch Error.fromRaw(value) {
  | Response(error) => Some(Int.toFloat(Error.status(error)))
  | _ => None
  }

let getErrorName = value =>
  switch Error.lexReason(value) {
  | Lex(error) => Some(Error.lexCode(error))
  | _ => None
  }

// The SDK checks both matching NSID and the method's declared response errors.
let matchXrpcError = Error.matchMethodError

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external getRecord: RescriptAtproto.Client.method<unknown, unknown> = "getRecord"

external errorReason: unknown => JsPromise.reason = "%identity"

// An older PDS can return only the legacy message for a missing record.
let isRecordNotFoundError = value =>
  matchXrpcError(value, getRecord) === Some("RecordNotFound") ||
    switch errorReason(value) {
    | Error(error) => String.includes(JsError.message(error), "Could not locate record:")
    | _ => false
    }
