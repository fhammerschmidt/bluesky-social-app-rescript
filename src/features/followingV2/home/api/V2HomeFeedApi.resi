type params = {client: RescriptAtproto.Client.t, userInterests?: string}
type source = [#discover]

type api = {
  peekLatest: option<{source?: source}> => promise<option<FeedApiTypes.item>>,
  fetch: FeedApiTypes.timelineFetchParams => promise<FeedApiTypes.timelinePage>,
}

let \"FALLBACK_MARKER_POST": FeedApiTypes.item
let make: params => api
let \"HomeFeedAPI": params => api
