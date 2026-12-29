module Types = ActivityRowTypes
type selection = {moderationOpts: ProfileModeration.options, applyProfileShadow: MapProfiles.mapper}
type timeline = {...Rows.timelinePage, cursor: option<string>}
type recommendation = {view: unknown, feedContext?: string}

type recommendations = {
  items: array<recommendation>,
  recIdStr: string,
  feedUri: string,
  feedDid: string,
}

@get @return(nullable) external recId: recommendations => option<string> = "recIdStr"
type timelineParams = {cursor: option<string>}
type recommendationParams = {limit: int, langs?: array<string>}
type publicationParams = {kind: [#publications], limit: int, langs?: array<string>}

type selectedRecommendations = {
  items: array<Types.recommendedItem>,
  recIdStr: string,
  feedUri: string,
  feedDid: string,
}

type keyArgs = {viewer: option<string>, acceptLanguage: string, userInterests: string}
type publicationKeyArgs = {did: Nullable.t<string>, acceptLanguage: string, userInterests: string}

@module("#/state/cache/profileShadow")
external useApplyProfileShadow: unit => MapProfiles.mapper = "useApplyProfileShadow"

@module("#/state/queries") @scope(("STALE", "SECONDS"))
external fifteenSeconds: float = "FIFTEEN"

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getTimeline: RescriptAtproto.Client.method<timelineParams, timeline> =
  "getAtmosphereTimelineV2"

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getRecommendedActivity: RescriptAtproto.Client.method<
  recommendationParams,
  recommendations,
> = "getAtmosphereRecommendedActivity"

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getRecommendedPublications: RescriptAtproto.Client.method<
  publicationParams,
  recommendations,
> = "getAtmosphereRecommendations"

let headers = (userInterests, acceptLanguage) =>
  dict{
    ...FeedRequestHeaders.createBskyAppviewHeaders(),
    ...FeedRequestHeaders.createBskyTopicsHeader(Some(userInterests)),
    "Accept-Language": acceptLanguage,
  }

let useInputs = () => {
  let {contentLanguages} = LanguagePreferences.useLanguagePrefs()
  let {data: preferences} = RecommendationQueries.usePreferences()
  let acceptLanguage = Array.join(contentLanguages, ",")
  let userInterests = FeedRequestHeaders.aggregateUserInterests(preferences)
  let moderationOpts = ListQueryContext.useModerationOptsOption()
  let applyProfileShadow = useApplyProfileShadow()
  (contentLanguages, acceptLanguage, userInterests, moderationOpts, applyProfileShadow)
}

@get
external articleProfiles: AtmosphereContent.articleView => Nullable.t<
  array<ProfileModeration.view>,
> = "associatedProfiles"

@get external livestreamActive: AtmosphereContent.livestreamView => Nullable.t<bool> = "active"
@get external livestreamEndedAt: AtmosphereContent.livestreamView => Nullable.t<string> = "endedAt"

@get
external livestreamProfiles: AtmosphereContent.livestreamView => Nullable.t<
  array<ProfileModeration.view>,
> = "associatedProfiles"

let associatedProfiles = content =>
  switch content {
  | AtmosphereContent.Article({view}) => articleProfiles(view)
  | Publication({view}) => ActivityContentFields.publicationAuthorProfiles(view)
  | Gallery({view}) => view.associatedProfiles
  | Livestream({view}) => livestreamProfiles(view)
  }

let isLive = view =>
  JsValue.isTruthy(livestreamActive(view)) && !JsValue.isTruthy(livestreamEndedAt(view))
