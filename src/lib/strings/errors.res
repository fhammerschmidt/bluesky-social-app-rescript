module Xrpc = RescriptAtproto.XrpcError
let isNetworkError = NetworkError.isNetworkError
@send external rawString: unknown => string = "toString"

let toDisplayString = (value, str) =>
  switch Xrpc.lexReason(value) {
  | Lex(error) =>
    let message = Xrpc.lexMessage(error)
    if message !== "" {
      message
    } else {
      Xrpc.lexCode(error)
    }
  | _ =>
    if String.startsWith(str, "Error: ") {
      String.slice(str, ~start=7)
    } else {
      str
    }
  }

let appPasswordPermissions = str =>
  String.includes(str, "Bad token scope") || String.includes(str, "Bad token method")

let cleanError = value => {
  if !JsValue.isTruthy(value) {
    ""
  } else {
    // Match full native stringification, including the class and lexicon code,
    // but show the original human-readable message when no special case applies.
    let str = if typeof(value) === #string {
      JsValue.toString(value)
    } else {
      rawString(value)
    }
    if isNetworkError(value) {
      Lingui.t`Unable to connect. Please check your internet connection and try again.`
    } else if (
      String.includes(str, "Upstream Failure") ||
      String.includes(str, "UpstreamFailure") ||
      String.includes(str, "NotEnoughResources") ||
      String.includes(str, "pipethrough network error")
    ) {
      Lingui.t`The server appears to be experiencing issues. Please try again in a few moments.`
    } else if (
      String.includes(str, "Do not have authorization to set preferences") &&
      String.includes(str, "app.bsky.actor.defs#personalDetailsPref")
    ) {
      Lingui.t`You cannot update your birthdate while using an app password. Please sign in with your main password to update your birthdate.`
    } else if appPasswordPermissions(str) {
      Lingui.t`This feature is not available while using an App Password. Please sign in with your main password.`
    } else if String.includes(str, "Account has been suspended") {
      Lingui.t`Account has been suspended`
    } else if String.includes(str, "Account is deactivated") {
      Lingui.t`Account is deactivated`
    } else if String.includes(str, "Profile not found") {
      Lingui.t`Profile not found`
    } else if String.includes(str, "Unable to resolve handle") {
      Lingui.t`Unable to resolve handle`
    } else {
      toDisplayString(value, str)
    }
  }
}

let isErrorMaybeAppPasswordPermissions = value =>
  switch Xrpc.xrpcReason(value) {
  | Xrpc(error) =>
    Xrpc.xrpcCode(error) === "InvalidToken" && appPasswordPermissions(Xrpc.xrpcMessage(error))
  | _ => appPasswordPermissions(JsValue.toString(value))
  }

// Capture the changing native Expo cancellation error names.
let isCancelledError = value =>
  JsValue.toString(value)->String.toLowerCase->String.includes("cancel")

let retryableErrors = [408., 425., 429., 500., 502., 503., 504., 522., 524.]
let isRetryableHttpStatus = status => retryableErrors->Array.includes(status)

let shouldRetryError = value =>
  switch Xrpc.xrpcReason(value) {
  | Xrpc(error) => Xrpc.shouldRetry(error)
  | _ => false
  }
