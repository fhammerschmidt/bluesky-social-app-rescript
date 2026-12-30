type requestUpdateResult = {tokenRequired: bool}
type updateRequest = {email: string, emailAuthFactor?: bool, token: option<string>}

@module("#/lexicons") @scope(("com", "atproto", "server"))
external requestEmailUpdate: RescriptAtproto.Client.method<unit, requestUpdateResult> =
  "requestEmailUpdate"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external requestEmailConfirmation: RescriptAtproto.Client.method<unit, unit> =
  "requestEmailConfirmation"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external updateEmail: RescriptAtproto.Client.method<updateRequest, unit> = "updateEmail"

let normalizeToken = token =>
  token->Option.map(value => {
    if JsValue.isTruthy(value) {
      switch Password.checkAndFormatResetCode(value) {
      | Password.Valid(formatted) => formatted
      | Invalid => value
      }
    } else {
      value
    }
  })
