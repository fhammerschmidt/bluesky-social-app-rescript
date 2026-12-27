@module("#/logger") @scope("logger") external logError: string => unit = "error"

// Expiry check only, not a signature or revocation check.
let isJwtExpired = token =>
  try {
    let expiry = JwtDecode.decode(token)->JwtDecode.expiry
    if !JsValue.isTruthy(expiry) {
      true
    } else {
      Math.floor(Date.now() / 1000.0) >= JsValue.toNumberValue(expiry)
    }
  } catch {
  | _ =>
    logError("session: could not decode jwt")
    true
  }

let isAppPassword = token =>
  JwtDecode.decode(token)->JwtDecode.scope === JsValue.toUnknown("com.atproto.appPass")
