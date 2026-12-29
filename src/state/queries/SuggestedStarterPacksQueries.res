type options = {enabled?: bool, overrideInterests?: array<string>}

type data = {
  starterPacks: array<StarterPackQueryContext.pack>,
  recIdStr?: string,
  recId?: string,
}

type kind = Explore | Onboarding
type exploreParams = {}
type onboardingParams = {limit: float}
module Client = RescriptAtproto.Client

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getExplorePacks: Client.method<exploreParams, data> = "getSuggestedStarterPacks"

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getOnboardingPacks: Client.method<onboardingParams, data> =
  "getOnboardingSuggestedStarterPacks"

let createKey = (kind, interests) => (
  switch kind {
  | Explore => "suggested-starter-packs"
  | Onboarding => "onboarding-suggested-starter-packs"
  },
  interests->Option.map(interests => interests->Array.join(",")),
)

let createSuggestedStarterPacksQueryKey = interests => createKey(Explore, interests)
let createOnboardingSuggestedStarterPacksQueryKey = interests => createKey(Onboarding, interests)

let useStarterPacksQuery = (kind, {?enabled, ?overrideInterests}: options) => {
  let client = ListQueryContext.useAppviewClient()
  let {data: preferences} = RecommendationQueries.usePreferences()
  // The original hooks snapshot this on render, not when the request starts.
  let contentLangs = LanguagePreferences.getContentLanguages()->Array.join(",")
  ReactQuery.useEnabledStaleQuery({
    enabled: JsValue.isTruthy(preferences) && enabled !== Some(false),
    staleTime: RecommendationQueries.threeMinutes,
    queryKey: createKey(kind, overrideInterests),
    queryFn: async () => {
      let interests = switch overrideInterests {
      | Some(interests) => interests->Array.join(",")
      | None => FeedRequestHeaders.aggregateUserInterests(preferences)
      }
      let headers = dict{
        ...FeedRequestHeaders.createBskyTopicsHeader(Some(interests)),
        "Accept-Language": contentLangs,
      }
      let data = switch kind {
      | Explore =>
        await Client.callWithHeaders(
          client,
          getExplorePacks,
          ({}: exploreParams),
          {headers: headers},
        )
      | Onboarding =>
        await Client.callWithHeaders(client, getOnboardingPacks, {limit: 6.}, {headers: headers})
      }
      {...data, recId: ?data.recIdStr}
    },
  })
}

let useSuggestedStarterPacksQuery = options => useStarterPacksQuery(Explore, options)
let useOnboardingSuggestedStarterPacksQuery = options => useStarterPacksQuery(Onboarding, options)
