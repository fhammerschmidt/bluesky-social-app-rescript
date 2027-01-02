module Client = RescriptAtproto.Client
module Post = RescriptAtproto.PostView

type replyParent
type reason
type sourceReason = {@as("$type") tag: [#reasonFeedSource], uri: string, href: string}
type reply = {parent: replyParent, root: replyParent, grandparentAuthor?: ProfileModeration.view}
type item = {post: Post.t, reply?: reply, reason?: reason}
type page = {cursor?: string, feed: array<item>}
type source = [#discover]
type timelinePage = {cursor?: string, startCursor?: string, source?: source, feed: array<item>}
type fetchParams = {cursor: option<string>, limit: float, signal?: Abort.signal}

type timelineFetchParams = {
  cursor: option<string>,
  since?: string,
  source?: source,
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
@val external dev: bool = "__DEV__"
type customParams = {feed: string, limit?: float, cursor?: string}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external customFeed: Client.method<customParams, Nullable.t<page>> = "getFeed"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external customFeedPage: Client.method<customParams, page> = "getFeed"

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

@get external reasonTag: 'a => option<string> = "$type"

let isReasonFeedSource = reason =>
  JsValue.isTruthy(reason) &&
  typeof(reason) === #object &&
  JsObject.hasProperty(reason, "$type") &&
  reasonTag(reason) === Some("reasonFeedSource")

// The source tag is the existing app-specific guard; retain the raw object
// after that check rather than reconstructing fields.
let asReasonFeedSource = reason => {
  module Guard = {
    external narrow: reason => sourceReason = "%identity"
  }
  isReasonFeedSource(reason) ? Some(Guard.narrow(reason)) : None
}

// The merged-source request always has these fields in this order; preserve
// the existing SDK query-string order rather than the open custom params view.
type mergeRequest = {cursor: option<string>, limit: float, feed: string}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external customFeedMerge: Client.method<mergeRequest, page> = "getFeed"

@get external replyParentUri: replyParent => string = "uri"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external reasonRepost: LexiconBindings.schema<reason> = "reasonRepost"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external reasonPin: LexiconBindings.schema<reason> = "reasonPin"

@get @return(nullable) external replyOf: item => option<reply> = "reply"
