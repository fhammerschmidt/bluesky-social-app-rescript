type options = {onSuccess?: unit => unit, onError?: unit => unit}
type params = {token: string}
type request = {email: string, token: string}

@module("#/lexicons") @scope(("com", "atproto", "server"))
external confirmEmail: RescriptAtproto.Client.method<request, unit> = "confirmEmail"

@module("#/state/session") external usePdsClient: unit => RescriptAtproto.Client.t = "usePdsClient"

let useConfirmEmail = (opts: option<options>) => {
  let {?onSuccess, ?onError} = opts->Option.getOr({})
  let client = usePdsClient()
  let {currentAccount} = SessionAccount.useSession()
  let {refreshSession} = AccountSecurityUi.useSessionApi()
  ReactQuery.useMutationWithOptionalCallbacks({
    run: async ({token}: params) => {
      let email = switch currentAccount->Option.flatMap(account => account.email) {
      | Some(email) if JsValue.isTruthy(email) => email
      | _ => JsError.throwWithMessage("No email found for the current account")
      }
      let token = switch Password.checkAndFormatResetCode(token) {
      | Password.Valid(value) => value
      | Invalid => String.trim(token)
      }
      await client->RescriptAtproto.Client.call(confirmEmail, {email: String.trim(email), token})
      let _ = await refreshSession()
    },
    success: ?onSuccess,
    failure: ?onError,
  })
}
