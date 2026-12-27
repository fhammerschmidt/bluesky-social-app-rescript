module Types = FeedApiTypes
module Client = RescriptAtproto.Client
module Post = RescriptAtproto.PostView

type params = {client: Client.t, feedParams: Types.authorParams}
type reason

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external reasonRepost: LexiconBindings.schema<reason> = "reasonRepost"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external reasonPin: LexiconBindings.schema<reason> = "reasonPin"

let rec isAuthorReplyChain = (actor, post: Types.item, posts: array<Types.item>) => {
  if Post.authorDid(post.post) !== actor {
    false
  } else {
    switch post.reply->Option.flatMap(reply =>
      JsValue.isTruthy(reply)
        ? LexiconBindings.asType(LexiconBindings.postView, reply.parent)->Nullable.toOption
        : None
    ) {
    | None => true
    | Some(parent) if Post.authorDid(parent) !== actor => false
    | Some(parent) =>
      switch posts->Array.find(item => Post.uri(item.post) === Post.uri(parent)) {
      | None => true
      | Some(parent) => JsValue.isTruthy(isAuthorReplyChain(actor, parent, posts))
      }
    }
  }
}

let authorThreads = params => params.Types.filter === Some("posts_and_author_threads")

let getParams = params =>
  ObjectSpread.copyUpdate(params, (): Types.pinOverride => {includePins: authorThreads(params)})

let filter = (params, feed: array<Types.item>) =>
  if authorThreads(params) {
    feed->Array.filter(post => {
      let reply = post.reply
      let repost = LexiconBindings.isType(reasonRepost, post.reason)
      let pin = LexiconBindings.isType(reasonPin, post.reason)
      !JsValue.isTruthy(reply) || repost || pin || isAuthorReplyChain(params.actor, post, feed)
    })
  } else {
    feed
  }

let make = ({client, feedParams}: params): Types.api => {
  peekLatest: () =>
    Types.peek(client, Types.authorFeed, Types.withLimit(getParams(feedParams), 1.0)),
  fetch: async ({cursor, limit}) => {
    let {?cursor, feed}: Types.page = await client->Client.call(
      Types.authorFeed,
      Types.withPage(getParams(feedParams), cursor, limit),
    )
    {?cursor, feed: filter(getParams(feedParams), feed)}
  },
}

let \"AuthorFeedAPI" = make
