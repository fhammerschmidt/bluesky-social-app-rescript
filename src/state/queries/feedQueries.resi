type popularPage
@get external pageFeeds: popularPage => array<RescriptAtproto.FeedView.t> = "feeds"
type options = {limit?: float, enabled?: bool}
let \"KNOWN_AUTHED_ONLY_FEEDS": array<string>
let createGetPopularFeedsQueryKey: Nullable.t<options> => (string, option<float>)

let useGetPopularFeedsQuery: Nullable.t<options> => Bindings.ReactQuery.infiniteQueryResult<
  popularPage,
>

let useSearchPopularFeedsMutation: unit => Bindings.ReactQuery.variableMutationResult<
  string,
  array<RescriptAtproto.FeedView.t>,
>

let createPopularFeedsSearchQueryKey: string => array<string>
type popularSearch = {query: string, enabled?: bool}
let usePopularFeedsSearch: popularSearch => Bindings.ReactQuery.infiniteQueryResult<popularPage>

type savedFeedSourceInfo = {
  displayName: string,
  uri: string,
  feedDescriptor: string,
  savedFeed: RescriptAtproto.SavedFeed.t,
}

let \"FEED_INFO_RQKEY_ROOT": string
let usePinnedFeedsInfos: unit => Bindings.ReactQuery.fullQueryResult<array<savedFeedSourceInfo>>

@tag("type")
type savedFeedItem =
  | @as("feed") Feed({config: RescriptAtproto.SavedFeed.t, view: RescriptAtproto.FeedView.t})
  | @as("list") List({config: RescriptAtproto.SavedFeed.t, view: RescriptAtproto.Graph.listView})
  | @as("timeline") Timeline({config: RescriptAtproto.SavedFeed.t, view: unit})

type savedResult = {count: int, feeds: array<savedFeedItem>}
let useSavedFeeds: unit => Bindings.ReactQuery.fullQueryResult<savedResult>
let useFeedInfo: option<string> => Bindings.ReactQuery.fullQueryResult<Nullable.t<FeedSourceInfo.t>>
let isFeedSourceFeedInfo: FeedSourceInfo.t => bool
let feedSourceInfoQueryKey: FeedSourceInfo.queryProps => array<string>
let hydrateFeedGenerator: RescriptAtproto.FeedView.t => FeedSourceInfo.t
let hydrateList: RescriptAtproto.Graph.listView => FeedSourceInfo.t
let getFeedTypeFromUri: string => [#feed | #list]
let getAvatarTypeFromUri: string => [#algo | #list]

let useFeedSourceInfoQuery: FeedSourceInfo.queryProps => Bindings.ReactQuery.queryResultWithError<
  FeedSourceInfo.t,
>

let precacheList: (Bindings.ReactQuery.client, RescriptAtproto.Graph.listView) => unit
let precacheFeedFromGeneratorView: (Bindings.ReactQuery.client, RescriptAtproto.FeedView.t) => unit
