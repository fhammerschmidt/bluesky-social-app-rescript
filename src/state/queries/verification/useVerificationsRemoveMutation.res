module Client = RescriptAtproto.Client

type input = {
  profile: ProfileModeration.view,
  verifications: array<ProfileModeration.verificationEntry>,
}

let useVerificationsRemoveMutation = () => {
  let ax = PostUi.useAnalytics()
  let appviewClient = SessionContexts.useAppviewClient()
  let pdsClient = SessionContexts.usePdsClient()
  let {currentAccount} = SessionContexts.useSession()
  let updateCache = UseUpdateProfileVerificationCache.useUpdateProfileVerificationCache()
  ReactQuery.useAsyncSuccessMutation({
    mutationFn: async ({profile, verifications}: input) => {
      if currentAccount->Option.isNone {
        JsExn.throw(JsError.make("User not logged in"))
      }
      let uris = verifications->Array.map(entry => entry.ProfileModeration.uri)

      (
        await Promise.all(
          uris->Array.map(uri =>
            pdsClient->Client.deleteDefault(
              UseVerificationCreateMutation.verificationSchema,
              {rkey: RescriptAtproto.AtUri.make(uri)->RescriptAtproto.AtUri.rkeySafe},
            )
          ),
        )
      )->ignore

      (
        await UseVerificationCreateMutation.until(
          5,
          1000.,
          (profile, _) =>
            profile->Option.mapOr(false, profile =>
              !(
                UseVerificationCreateMutation.verifications(profile)->Array.some(entry =>
                  uris->Array.includes(entry.ProfileModeration.uri)
                )
              )
            ),
          () =>
            appviewClient->Client.call(
              ProfileQueries.getProfile,
              {actor: ProfileModeration.did(profile)},
            ),
        )
      )->ignore
    },
    onSuccess: async (_, {profile}: input) => {
      PostUi.metricEvent(ax, MetricEvent.verificationRevoke, {})
      await updateCache({profile: profile})
    },
  })
}
