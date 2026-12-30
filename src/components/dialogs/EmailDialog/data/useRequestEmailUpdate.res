let useRequestEmailUpdate = () => {
  let client = SessionContexts.usePdsClient()
  ReactQuery.useMutationWithVariables({
    mutationFn: async () =>
      await client->RescriptAtproto.Client.callWithoutParams(EmailDialogApi.requestEmailUpdate),
  })
}
