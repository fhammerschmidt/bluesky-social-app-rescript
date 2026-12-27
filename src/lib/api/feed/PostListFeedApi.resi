type uriParams = {uris: array<string>}
type params = {client: RescriptAtproto.Client.t, feedParams: uriParams}
type peekItem = {post: option<RescriptAtproto.PostView.t>}
type listFetchParams = {cursor: option<string>}

type api = {
  peekLatest: unit => promise<peekItem>,
  fetch: listFetchParams => promise<FeedApiTypes.page>,
}

let make: params => api
let \"PostListFeedAPI": params => api
