type profile = ProfileModeration.view
type actorParams = {actor: string}
type actorResponse = {suggestions: array<profile>, recIdStr: option<string>}
type data = {suggestions: array<profile>, recId: option<string>}
type options = {did: string, enabled?: bool, staleTime?: float}
type suggestion = {actor: profile, recId?: string}

type dismissQuery = {
  profiles: array<suggestion>,
  recId: option<string>,
  onDismiss: string => unit,
  isLoading: bool,
  error: Null.t<JsError.t>,
}

let suggestedFollowsQueryKeyRoot = "suggested-follows"
let suggestedFollowsByActorQueryKeyRoot = "suggested-follows-by-actor"
let suggestedFollowsByActorQueryKey = did => [suggestedFollowsByActorQueryKeyRoot, did]
@module("#/state/queries") @scope(("STALE", "MINUTES")) external fiveMinutes: float = "FIVE"

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getSuggestedFollowsByActor: RescriptAtproto.Client.method<actorParams, actorResponse> =
  "getSuggestedFollowsByActor"

let useSuggestedFollowsByActorQuery = ({did, ?enabled, ?staleTime}: options) => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useOptionalEnabledStaleQuery({
    staleTime: staleTime->Option.getOr(fiveMinutes),
    queryKey: suggestedFollowsByActorQueryKey(did),
    queryFn: async () => {
      let response = await RescriptAtproto.Client.call(
        client,
        getSuggestedFollowsByActor,
        {actor: did},
      )
      let suggestions = response.suggestions->Array.filter(profile =>
        !(
          ProfileModeration.viewer(profile)
          ->Nullable.toOption
          ->Option.mapOr(false, viewer => JsValue.isTruthy(ProfileModeration.following(viewer)))
        )
      )
      {suggestions, recId: response.recIdStr}
    },
    enabled,
  })
}

external cacheRecord: dict<unknown> => data = "%identity"
type suggestionOverride = {suggestions: array<profile>}

let removeByDid = (previous: data, dismissedDid) => {
  if AppEnv.isWeb {
    let fields = dict{}
    JsObject.copyOwnEnumerableTo(fields, previous)
    let suggestions =
      previous.suggestions->Array.filter(s => ProfileModeration.did(s) !== dismissedDid)
    JsObject.defineProperty(
      fields,
      JsObject.String("suggestions"),
      {value: JsValue.toUnknown(suggestions), enumerable: true, configurable: true, writable: true},
    )->ignore
    cacheRecord(fields)
  } else {
    JsObject.copyWithOverrides(
      previous,
      (
        {
          suggestions: previous.suggestions->Array.filter(s =>
            ProfileModeration.did(s) !== dismissedDid
          ),
        }: suggestionOverride
      ),
    )
  }
}

let useSuggestedFollowsByActorWithDismiss = (
  {did, ?enabled, ?staleTime}: options,
): dismissQuery => {
  let query = useSuggestedFollowsByActorQuery({did, ?enabled, ?staleTime})
  let isLoading = ReactQuery.fullLoadingObserved(query)
  let data = ReactQuery.fullData(query)
  let error = ReactQuery.fullDefaultError(query)
  let queryClient = ReactQuery.useQueryClient()
  let onDismiss = React.useCallback2(dismissedDid => {
    ReactQuery.updateQueryData(queryClient, suggestedFollowsByActorQueryKey(did), previous =>
      switch previous {
      | Nullable.Value(previous) => Nullable.Value(removeByDid(previous, dismissedDid))
      | _ => previous
      }
    )->ignore
  }, (did, queryClient))
  let suggestions = data->Option.map(data => data.suggestions)
  let recId = data->Option.flatMap(data => data.recId)
  let profiles = React.useMemo2(
    () => suggestions->Option.getOr([])->Array.map((actor): suggestion => {actor, ?recId}),
    (suggestions, recId),
  )
  {profiles, recId, onDismiss, isLoading, error}
}

type cachedPage = {actors: array<profile>}

@get
external cachedPages: ReactQuery.infiniteData<cachedPage> => Nullable.t<array<cachedPage>> = "pages"

let findAllProfilesInSuggestedFollowsQueryData = (queryClient, did) =>
  NativeControl.flatMapGenerator(
    () => {
      let entries: array<(ReactQuery.queryKey, Nullable.t<ReactQuery.infiniteData<cachedPage>>)> =
        queryClient->ReactQuery.getQueriesData({queryKey: [suggestedFollowsQueryKeyRoot]})
      entries->Array.asIterable
    },
    ((_, response)) =>
      switch response {
      | Nullable.Value(response) =>
        switch cachedPages(response) {
        | Nullable.Value(pages) =>
          NativeControl.flatMapGenerator(
            () => pages->Array.asIterable,
            page => RecommendationQueries.matchingProfiles(() => page.actors, did),
          )
        | _ => []->Array.asIterable
        }
      | _ => []->Array.asIterable
      },
  )

let findAllProfilesInSuggestedFollowsByActorQueryData = (queryClient, did) =>
  NativeControl.flatMapGenerator(
    () => {
      let entries: array<(ReactQuery.queryKey, Nullable.t<data>)> =
        queryClient->ReactQuery.getQueriesData({queryKey: [suggestedFollowsByActorQueryKeyRoot]})
      entries->Array.asIterable
    },
    ((_, response)) =>
      switch response {
      | Nullable.Value(response) =>
        RecommendationQueries.matchingProfiles(() => response.suggestions, did)
      | _ => []->Array.asIterable
      },
  )

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.generate(() =>
    NativeControl.flatMapDelegateGenerator(
      () =>
        [
          () => findAllProfilesInSuggestedFollowsQueryData(queryClient, did),
          () => findAllProfilesInSuggestedFollowsByActorQueryData(queryClient, did),
        ]->Array.asIterable,
      make => make(),
    )
  )
