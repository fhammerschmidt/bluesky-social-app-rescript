type props = {enabled?: bool}
type response = {feeds: array<RescriptAtproto.FeedView.t>, recIdStr: option<string>}
type rankedFeed = {feed: RescriptAtproto.FeedView.t, position: int}
type data = {feeds: array<rankedFeed>, recId: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getSuggestedFeeds: RescriptAtproto.Client.method<
  RecommendationQueries.discoverParams,
  response,
> = "getSuggestedFeeds"

let \"DEFAULT_LIMIT" = 15.0
let createGetSuggestedFeedsQueryKey = () => ["suggested-feeds"]

let useGetSuggestedFeedsQuery = ({?enabled}: props) => {
  let client = ListQueryContext.useAppviewClient()
  let {data: preferences} = RecommendationQueries.usePreferences()
  let savedFeeds = preferences->Option.flatMap(FeedRequestHeaders.savedFeeds)
  ReactQuery.useEnabledStaleQuery({
    enabled: JsValue.isTruthy(preferences) && enabled !== Some(false),
    staleTime: RecommendationQueries.threeMinutes,
    queryKey: createGetSuggestedFeedsQueryKey(),
    queryFn: async () => {
      let headers = RecommendationQueries.headers(() =>
        FeedRequestHeaders.aggregateUserInterests(preferences)
      )
      let response = await RescriptAtproto.Client.callWithHeaders(
        client,
        getSuggestedFeeds,
        {limit: \"DEFAULT_LIMIT"},
        {headers: headers},
      )
      // Preserve original recommendation rank even when a saved feed is filtered.
      let feeds = JsArray.flatMapWithIndex(response.feeds, (feed, position) => {
        let saved =
          savedFeeds->Option.mapOr(false, saved =>
            JsValue.isTruthy(
              JsArray.findRaw(
                saved,
                item =>
                  RescriptAtproto.SavedFeed.value(item) === RescriptAtproto.FeedView.uri(feed),
              ),
            )
          )
        saved ? [] : [{feed, position}]
      })
      {feeds, recId: response.recIdStr}
    },
  })
}
