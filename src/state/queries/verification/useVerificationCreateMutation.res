module Client = RescriptAtproto.Client

type input = {profile: ProfileModeration.view}
type record = {subject: string, createdAt: string, handle: string, displayName: string}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external verificationSchema: Client.recordSchema<record> = "verification"

@module("#/lib/async/until")
external until: (
  int,
  float,
  (option<ProfileModeration.view>, JsPromise.reason) => bool,
  unit => promise<ProfileModeration.view>,
) => promise<bool> = "until"

let verifications = profile =>
  profile
  ->ProfileModeration.verification
  ->Nullable.toOption
  ->Option.mapOr([], value => value.verifications)

let useVerificationCreateMutation = () => {
  let ax = PostUi.useAnalytics()
  let appviewClient = SessionContexts.useAppviewClient()
  let pdsClient = SessionContexts.usePdsClient()
  let {currentAccount} = SessionContexts.useSession()
  let updateCache = UseUpdateProfileVerificationCache.useUpdateProfileVerificationCache()
  ReactQuery.useAsyncSuccessMutation({
    mutationFn: async ({profile}: input) => {
      if currentAccount->Option.isNone {
        JsExn.throw(JsError.make("User not logged in"))
      }
      let did = ProfileModeration.did(profile)
      let displayName =
        ProfileModeration.displayName(profile)->Option.filter(JsValue.isTruthy)->Option.getOr("")
      let created = await pdsClient->Client.createDefault(
        verificationSchema,
        {
          subject: did,
          createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
          handle: ProfileModeration.handle(profile),
          displayName,
        },
      )
      let uri = RescriptAtproto.AtUri.uriStringToString(created.uri)

      (
        await until(
          5,
          1000.,
          (profile, _) =>
            profile->Option.mapOr(false, profile =>
              verifications(profile)->Array.some(entry => entry.ProfileModeration.uri === uri)
            ),
          () => appviewClient->Client.call(ProfileQueries.getProfile, {actor: did}),
        )
      )->ignore
    },
    onSuccess: async (_, {profile}: input) => {
      PostUi.metricEvent(ax, MetricEvent.verificationCreate, {})
      await updateCache({profile: profile})
    },
  })
}
