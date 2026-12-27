module Client = RescriptAtproto.Client
module Post = RescriptAtproto.PostView

type replyParent
type reason
type reply = {parent: replyParent}
type item = {post: Post.t, reply?: reply, reason?: reason}
type page = {cursor?: string, feed: array<item>}
type timelinePage = {cursor?: string, startCursor?: string, feed: array<item>}
type fetchParams = {cursor: option<string>, limit: float, signal?: Abort.signal}

type timelineFetchParams = {
  cursor: option<string>,
  since?: string,
  limit: float,
  signal?: Abort.signal,
}

type api = {peekLatest: unit => promise<option<item>>, fetch: fetchParams => promise<page>}

type timelineApi = {
  peekLatest: unit => promise<option<item>>,
  fetch: timelineFetchParams => promise<timelinePage>,
}

type timelineParams = {cursor: option<string>, limit: float}
type timelineParamsV2 = {cursor: option<string>, since: option<string>, limit: float}
type peekParams = {limit: float}
type actorParams = {actor: string, limit?: float, cursor?: string}

type authorParams = {
  actor: string,
  limit?: float,
  cursor?: string,
  filter?: string,
  includePins?: bool,
}

type listParams = {list: string, limit?: float, cursor?: string, since?: string}
type limitOverride = {limit: float}
type pageOverride = {cursor: option<string>, limit: float}
type pinOverride = {includePins: bool}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external timelinePeek: Client.method<peekParams, page> = "getTimeline"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external timeline: Client.method<timelineParams, timelinePage> = "getTimeline"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external timelineV2: Client.method<timelineParamsV2, timelinePage> = "getTimeline"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external authorFeed: Client.method<authorParams, page> = "getAuthorFeed"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external actorLikes: Client.method<actorParams, page> = "getActorLikes"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external listFeed: Client.method<listParams, page> = "getListFeed"

let withLimit = (params, limit) => ObjectSpread.copyUpdate(params, () => {limit: limit})
let withPage = (params, cursor, limit) => ObjectSpread.copyUpdate(params, () => {cursor, limit})

let peek = async (client, method, params) => {
  let {feed}: page = await client->Client.call(method, params)
  feed->Array.get(0)
}

let fetch = async (client, method, params) => {
  let {?cursor, feed}: page = await client->Client.call(method, params)
  ({?cursor, feed}: page)
}
