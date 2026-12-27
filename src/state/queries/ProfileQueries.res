module Client = RescriptAtproto.Client

type actorInput = {actor: string}
type actorsInput = {actors: array<string>}
type profiles = {profiles: array<ProfileModeration.view>}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external getProfile: Client.method<actorInput, ProfileModeration.view> = "getProfile"

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external getProfiles: Client.method<actorsInput, profiles> = "getProfiles"

@module("#/state/queries") @scope(("STALE", "SECONDS")) external fifteenSeconds: float = "FIFTEEN"
@module("#/state/queries") @scope(("STALE", "SECONDS")) external thirtySeconds: float = "THIRTY"
@module("#/state/queries") @scope(("STALE", "MINUTES")) external fiveMinutes: float = "FIVE"

let precacheProfile = UnstableProfileCache.unstableCacheProfileView
let \"RQKEY" = ProfileQueryCache.\"RQKEY"
let profilesQueryKeyRoot = ProfileQueryCache.profilesQueryKeyRoot
let profilesQueryKey = ProfileQueryCache.profilesQueryKey

type profileOptions = {did: option<string>, staleTime?: float}

let useProfileQuery = ({did, ?staleTime}: profileOptions) => {
  // The stale time prevents a pre-existing observer UI render loop.
  let staleTime = staleTime->Option.getOr(fifteenSeconds)
  let client = ListQueryContext.useAppviewClient()
  let {getUnstableProfile} = UnstableProfileCache.useUnstableProfileViewCache()
  ReactQuery.useFocusPlaceholderQuery({
    ReactQuery.focusPlaceholderStaleTime: staleTime,
    refetchOnWindowFocus: true,
    focusPlaceholderKey: \"RQKEY"(did->Option.getOr("")),
    focusPlaceholderRun: async () =>
      await client->Client.call(getProfile, {actor: did->Option.getOr("")}),
    focusPlaceholder: () =>
      switch did {
      | Some(did) if did !== "" => getUnstableProfile(did)->Nullable.toOption
      | _ => None
      },
    focusPlaceholderEnabled: did->Option.mapOr(false, did => did !== ""),
  })
}

type profilesOptions = {handles: array<string>, maintainData?: bool}

let useProfilesQuery = ({handles, ?maintainData}: profilesOptions) => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.usePreviousPlaceholderQuery({
    ReactQuery.previousPlaceholderEnabled: handles->Array.length > 0,
    previousPlaceholderStaleTime: fiveMinutes,
    previousPlaceholderKey: profilesQueryKey(handles),
    previousPlaceholderRun: async () => await client->Client.call(getProfiles, {actors: handles}),
    previousPlaceholder: maintainData === Some(true) ? Some(ReactQuery.keepLatestData) : None,
  })
}

let usePrefetchProfileQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  let queryClient = ReactQuery.useQueryClient()
  React.useCallback2(async did => {
    await queryClient->ReactQuery.prefetchQuery({
      ReactQuery.staleTime: thirtySeconds,
      queryKey: \"RQKEY"(did),
      queryFn: async () => await client->Client.call(getProfile, {actor: did}),
    })
  }, (queryClient, client))
}

let findAllProfilesInQueryData = ProfileQueryCache.findAllProfilesInQueryData
let findProfileQueryData = ProfileQueryCache.findProfileQueryData
