let useRequestEmailVerification = () => {
  let client = SessionContexts.usePdsClient()
  ReactQuery.useMutationWithVariables({
    mutationFn: async () => {
      await client->RescriptAtproto.Client.callWithoutParams(
        EmailDialogApi.requestEmailConfirmation,
      )
    },
  })
}
