module Types = V2PostFeedTypes
type prefs = PreferenceQueries.response

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => ReactQuery.fullQueryResult<prefs> = "usePreferencesQuery"

@module("#/state/queries/preferences/const")
external loggedOutPreferences: prefs = "DEFAULT_LOGGED_OUT_PREFERENCES"

external interestsView: prefs => FeedRequestHeaders.preferences = "%identity"

let aggregateUserInterests = prefs =>
  FeedRequestHeaders.aggregateUserInterests(prefs->Option.map(interestsView))

let create = (feedDesc, userInterests, client, fallback) =>
  switch PostFeedDescriptor.parse(feedDesc) {
  | Following if fallback => V2HomeFeedApi.make({client, ?userInterests})->Types.homeApi
  | Following | DefaultFollowing => V2FollowingFeedApi.make({client: client})->Types.timelineApi
  | Author({actor, filter}) =>
    AuthorFeedApi.make({client, feedParams: {actor, ?filter}})->Types.simpleApi
  | Likes(actor) => LikesFeedApi.make({client, feedParams: {actor: actor}})->Types.simpleApi
  | Custom(feed) =>
    CustomFeedApi.makeV2({client, feedParams: {feed: feed}, ?userInterests})->Types.simpleApi
  | List(list) => ListFeedApi.make({client, feedParams: {list: list}})->Types.simpleApi
  | Posts(uris) => PostListFeedApi.make({client, feedParams: {uris: uris}})->Types.postListApi
  | Demo => DemoFeedApi.make({client: client})->Types.simpleApi
  }

let usePostFeedFetcher = feedDesc => {
  let preferences = usePreferencesQuery()->ReactQuery.fullData
  let userInterests = aggregateUserInterests(preferences)
  let followingPinnedIndex =
    preferences
    ->Option.map(interestsView)
    ->Option.flatMap(FeedRequestHeaders.savedFeeds)
    ->Option.map(feeds =>
      feeds->Array.findIndex(feed =>
        RescriptAtproto.SavedFeed.pinned(feed) &&
        RescriptAtproto.SavedFeed.value(feed) === "following"
      )
    )
    ->Option.getOr(-1)
  let fallback = followingPinnedIndex === 0
  let {hasSession} = SessionAccount.useSession()
  let client = ListQueryContext.useAppviewClient()
  // V2 APIs hold no state across pages; a new API for every fetch and peek.
  let createFeedApi = () => create(feedDesc, Some(userInterests), client, fallback)
  let fetchPage = async (
    pageParam: option<Types.pageParam>,
    options: option<Types.fetchOptions>,
  ) => {
    let since = options->Option.flatMap(opts => opts.since)
    let limit = options->Option.flatMap(opts => opts.limit)->Option.getOr(30.)
    let api = createFeedApi()
    let response = await Types.fetch(
      api,
      {
        cursor: pageParam->Option.map(param => param.cursor),
        ?since,
        source: ?(pageParam->Option.flatMap(param => param.source)),
        limit,
      },
    )
    if !hasSession {
      FeedPostSelection.assertModeration(
        response.feed,
        switch preferences {
        | Some(p) if JsValue.isTruthy(p.moderationPrefs) => p.moderationPrefs
        | _ => loggedOutPreferences.moderationPrefs
        },
      )
    }
    let fetchedAt = Date.now()
    // 'since' is absent on ordinary pages but an own field on prepended ones.
    switch since {
    | Some(since) =>
      (
        {
          Types.cursor: response.cursor,
          startCursor: response.startCursor,
          since,
          source: response.source,
          feed: response.feed,
          fetchedAt,
        }: Types.rawPage
      )

    | None =>
      (
        {
          Types.cursor: response.cursor,
          startCursor: response.startCursor,
          source: response.source,
          feed: response.feed,
          fetchedAt,
        }: Types.rawPage
      )
    }
  }
  ({createFeedApi, fetchPage}: Types.fetcher)
}
