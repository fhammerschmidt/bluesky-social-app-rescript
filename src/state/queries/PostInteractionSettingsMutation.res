type input = BskyPreferences.postInteractionSettingsUpdate
type options = {onError?: JsPromise.reason => unit, onSettled?: unit => unit}

let usePostInteractionSettingsMutation = ({?onError, ?onSettled}: options) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = SessionContexts.usePdsClient()
  ReactQuery.useAsyncSuccessOptionalCallbacksMutation({
    mutationFn: async input => {
      let _ = await client->RescriptAtproto.Client.call(
        BskyPreferences.setPostInteractionSettings,
        input,
      )
    },
    onSuccess: async () =>
      await ReactQuery.invalidateQueries(
        queryClient,
        {queryKey: PreferenceQueries.preferencesQueryKey},
      ),
    onError,
    onSettled,
  })
}
