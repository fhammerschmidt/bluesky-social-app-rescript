type input = {email: string, token?: string}

@tag("status")
type result = | @as("tokenRequired") TokenRequired({}) | @as("success") Success({})

let updateEmailAndRefreshSession = async (client, refreshSession, email, token) => {
  await client->RescriptAtproto.Client.call(
    EmailDialogApi.updateEmail,
    {email: email->String.trim, token: EmailDialogApi.normalizeToken(token)},
  )
  let _ = await refreshSession()
}

let useUpdateEmail = () => {
  let client = SessionContexts.usePdsClient()
  let {refreshSession} = SessionContexts.useSessionApi()
  let {mutateAsync: requestEmailUpdate} = UseRequestEmailUpdate.useRequestEmailUpdate()
  ReactQuery.useMutationWithVariables({
    mutationFn: async ({email, ?token}: input): result => {
      if token->Option.mapOr(false, JsValue.isTruthy) {
        await updateEmailAndRefreshSession(client, refreshSession, email, token)
        Success({})
      } else {
        let {tokenRequired} = await requestEmailUpdate()
        if tokenRequired {
          TokenRequired({})
        } else {
          await updateEmailAndRefreshSession(client, refreshSession, email, token)
          Success({})
        }
      }
    },
  })
}
