module Post = RescriptAtproto.PostView
module Api = FeedApiTypes

type params = {
  mergeFeedEnabled?: bool,
  mergeFeedSources?: array<string>,
  feedCacheKey?: [#discover | #explore],
}

type item = {
  @as("_reactKey") reactKey: string,
  uri: string,
  post: Post.t,
  record: FeedSlice.postRecord,
  postNumbering: option<FeedSlice.numbering>,
  moderation: ProfileModeration.decision,
  parentAuthor: option<ProfileModeration.view>,
  isParentBlocked: bool,
  isParentNotFound: bool,
}

type slice = {
  @as("_reactKey") reactKey: string,
  @as("_isFeedPostSlice") isFeedPostSlice: bool,
  isIncompleteThread: bool,
  isFallbackMarker: bool,
  feedContext: option<string>,
  reqId: option<string>,
  reason: option<Api.reason>,
  feedPostUri: string,
  items: array<item>,
}

// Every native feed source has the same fetch/peek methods, including the
// broader Merge state. Keep its actual raw object on cached pages.
type api
external simpleApi: Api.api => api = "%identity"
external mergeApi: MergeFeedApi.api => api = "%identity"
external postListApi: PostListFeedApi.api => api = "%identity"
@send external fetch: (api, Api.fetchParams) => promise<Api.page> = "fetch"
@send external peekLatest: api => promise<option<Api.item>> = "peekLatest"

type unselectedPage = {api: api, cursor: option<string>, feed: array<Api.item>, fetchedAt: float}

type page = {
  api: api,
  tuner: FeedTuner.t,
  cursor: option<string>,
  fetchedAt: float,
  slices: array<slice>,
}

type pageParam = {api: api, cursor: string}
type unselectedData = {pageParams: array<option<pageParam>>, pages: array<unselectedPage>}
type data = {pageParams: array<option<pageParam>>, pages: array<page>}
