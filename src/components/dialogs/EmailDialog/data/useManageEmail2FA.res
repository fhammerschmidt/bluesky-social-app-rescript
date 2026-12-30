@tag("enabled")
type change = | @as(true) Enable({}) | @as(false) Disable({token: string})

let useManageEmail2FA = () => {
  let client = SessionContexts.usePdsClient()
  let {currentAccount} = SessionContexts.useSession()
  let {refreshSession} = SessionContexts.useSessionApi()
  ReactQuery.useMutationWithVariables({
    mutationFn: async change => {
      let email = switch currentAccount->Option.flatMap(account => account.email) {
      | Some(email) if JsValue.isTruthy(email) => email
      | _ => JsError.throwWithMessage("No email found for the current account")
      }
      let (enabled, token) = switch change {
      | Enable(_) => (true, None)
      | Disable({token}) => (false, Some(token))
      }
      await client->RescriptAtproto.Client.call(
        EmailDialogApi.updateEmail,
        {email, emailAuthFactor: enabled, token: EmailDialogApi.normalizeToken(token)},
      )
      let _ = await refreshSession()
    },
  })
}
