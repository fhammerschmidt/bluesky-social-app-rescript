type mergeParams = {mergeFeedEnabled?: bool, mergeFeedSources?: array<string>}

type params = {
  client: RescriptAtproto.Client.t,
  feedParams: mergeParams,
  feedTuners: array<FeedTuner.tunerFn>,
  userInterests?: string,
}

type source = {
  mutable cursor: option<string>,
  seenCursors: Set.t<string>,
  mutable queue: array<FeedApiTypes.item>,
  mutable hasMore: bool,
  fetchNext: float => promise<unit>,
}

type api = {
  mutable following: source,
  mutable customFeeds: array<source>,
  mutable feedCursor: float,
  mutable itemCursor: float,
  mutable sampleCursor: float,
  reset: unit => unit,
  peekLatest: unit => promise<option<FeedApiTypes.item>>,
  fetch: FeedApiTypes.fetchParams => promise<FeedApiTypes.page>,
}

let make: params => api
let \"MergeFeedAPI": params => api
