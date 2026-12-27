type props = {fetchLimit?: float, limit?: float, refetchOnWindowFocus?: bool}
type response = {trends: Nullable.t<array<TrendView.t>>, recIdStr: option<string>}
type data = {recId: option<string>, trends: array<TrendView.t>}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getTrends: RescriptAtproto.Client.method<RecommendationQueries.discoverParams, response> =
  "getTrends"

let \"DEFAULT_LIMIT" = 10.0
let \"DEFAULT_FETCH_LIMIT" = 20.0

let filterTrends = (trends, mutedWords, limit) => {
  let seen = Set.make()
  let filtered =
    trends
    ->Array.filter(trend => {
      let text = `${TrendView.topic(trend)} ${trend.TrendView.displayName} ${JsValue.toString(
          TrendView.category(trend),
        )}`
      !MutedWords.hasMutedWord({mutedWords, text})
    })
    ->Array.filter(trend => {
      if seen->Set.has(trend.TrendView.link) {
        false
      } else {
        seen->Set.add(trend.link)
        true
      }
    })
  JsArray.slice(filtered, 0.0, limit)
}

type keyOptions = {limit: float}
@unboxed type keyPart = Root(string) | Limit(keyOptions)

let createGetTrendsQueryKey = fetchLimit =>
  switch fetchLimit {
  | None => [Root("trends")]
  | Some(limit) => [Root("trends"), Limit({limit: limit})]
  }

let useGetTrendsQuery = (props: option<props>) => {
  let props = props->Option.getOr({})
  let client = ListQueryContext.useAppviewClient()
  let {data: preferences} = RecommendationQueries.usePreferences()
  let fetchLimit = props.fetchLimit->Option.getOr(\"DEFAULT_FETCH_LIMIT")
  let limit = props.limit->Option.getOr(\"DEFAULT_LIMIT")
  let moderationPrefs =
    preferences->Option.flatMap(prefs =>
      FeedRequestHeaders.moderationPrefs(prefs)->Nullable.toOption
    )
  let mutedWords = React.useMemo1(() =>
    moderationPrefs
    ->Option.flatMap(prefs => prefs.mutedWords->Nullable.toOption)
    ->Option.getOr([])
  , [moderationPrefs])
  ReactQuery.useSelectedStaleQuery({
    enabled: JsValue.isTruthy(preferences),
    refetchOnWindowFocus: props.refetchOnWindowFocus,
    staleTime: RecommendationQueries.threeMinutes,
    queryKey: createGetTrendsQueryKey(Some(fetchLimit)),
    queryFn: async () => {
      let headers = RecommendationQueries.headers(() =>
        FeedRequestHeaders.aggregateUserInterests(preferences)
      )
      let data = await RescriptAtproto.Client.callWithHeaders(
        client,
        getTrends,
        {limit: fetchLimit},
        {headers: headers},
      )
      if !JsValue.isTruthy(data.recIdStr) {
        RecommendationQueries.debug("useGetTrendsQuery response missing recIdStr")
      }
      data
    },
    select: React.useCallback2((data: response): data => {
      recId: data.recIdStr,
      trends: filterTrends(data.trends->Nullable.toOption->Option.getOr([]), mutedWords, limit),
    }, (limit, mutedWords)),
  })
}
