module Types = FeedApiTypes
module Client = RescriptAtproto.Client
module Post = RescriptAtproto.PostView

type uriParams = {uris: array<string>}
type params = {client: Client.t, feedParams: uriParams}
type postsResult = {posts: array<Post.t>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getPosts: Client.method<uriParams, postsResult> = "getPosts"

// The foreign response may have no posts; the original first-page peek then has an own undefined post.
type peekItem = {post: option<Post.t>}
type listFetchParams = {cursor: option<string>}
type api = {peekLatest: unit => promise<peekItem>, fetch: listFetchParams => promise<Types.page>}
let maxUrisPerRequest = 25.0

let make = ({client, feedParams: {uris}}: params): api => {
  let peek = ref(None)
  {
    peekLatest: async () =>
      switch peek.contents {
      | Some(post) => post
      | None => JsExn.throw(JsError.make("Has not fetched yet"))
      },
    fetch: async ({cursor}) => {
      let start = switch cursor {
      | Some(cursor) if cursor !== "" => JsValue.toNumber(cursor)
      | _ => 0.0
      }
      let end = start + maxUrisPerRequest
      let pageUris = JsArray.slice(uris, start, end)
      if pageUris->Array.length === 0 {
        {feed: []}
      } else {
        let {posts} = await client->Client.call(getPosts, {uris: pageUris})
        if start === 0.0 {
          peek := Some({post: posts->Array.get(0)})
        }
        let cursor = end < uris->Array.length->Int.toFloat ? Some(JsValue.toString(end)) : None
        {?cursor, feed: posts->Array.map((post): Types.item => {post: post})}
      }
    },
  }
}

let \"PostListFeedAPI" = make
