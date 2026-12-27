module Api = FeedApiTypes

type params = {feedCacheKey?: [#discover | #explore]}
type api
external simpleApi: Api.api => api = "%identity"
external timelineApi: Api.timelineApi => api = "%identity"
external homeApi: V2HomeFeedApi.api => api = "%identity"
external postListApi: PostListFeedApi.api => api = "%identity"
@send external fetch: (api, Api.timelineFetchParams) => promise<Api.timelinePage> = "fetch"
type peekOptions = {source: option<Api.source>}
@send external peekLatest: (api, peekOptions) => promise<option<Api.item>> = "peekLatest"

type pageParam = {cursor: string, source?: Api.source}

type rawPage = {
  cursor: option<string>,
  startCursor: option<string>,
  since?: string,
  source: option<Api.source>,
  feed: array<Api.item>,
  fetchedAt: float,
}

type page = {
  tuner: FeedTuner.t,
  cursor: option<string>,
  startCursor: option<string>,
  since: option<string>,
  source: option<Api.source>,
  fetchedAt: float,
  slices: array<FeedPostSelection.t>,
}

type rawData = {pages: array<rawPage>, pageParams: array<option<pageParam>>}
type data = {pageParams: array<option<pageParam>>, pages: array<page>}
type fetchOptions = {since?: string, limit?: float}

type fetcher = {
  createFeedApi: unit => api,
  fetchPage: (option<pageParam>, option<fetchOptions>) => promise<rawPage>,
}

// The fork shares root-wide cache operations with legacy, but never a key.
let key = (feedDesc, params: option<params>) => (
  PostFeedDescriptor.root,
  `v2|${feedDesc}`,
  params->Option.getOr({}),
)
