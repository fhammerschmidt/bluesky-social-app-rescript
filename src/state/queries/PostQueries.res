module Client = RescriptAtproto.Client
module Post = RescriptAtproto.PostView
module AtUri = RescriptAtproto.AtUri

type resolveParams = {handle: string}
type resolveResult = {did: string}

@module("#/lexicons") @scope(("com", "atproto", "identity"))
external resolveHandle: Client.method<resolveParams, resolveResult> = "resolveHandle"

type postsParams = {uris: array<string>}
type postsResult = {posts: array<Post.t>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getPosts: Client.method<postsParams, postsResult> = "getPosts"

let \"RQKEY" = uri => ["post", uri]

// Resolve a handle authority before asking the app view for its post.
let fetchPost = async (client, uri) => {
  let parsed = AtUri.make(uri)
  if !String.startsWith(AtUri.host(parsed), "did:") {
    let {did} = await client->Client.call(resolveHandle, {handle: AtUri.host(parsed)})
    AtUri.setHost(parsed, did)
  }
  let {posts} = await client->Client.call(
    getPosts,
    {uris: [parsed->AtUri.toString->AtUri.uriStringToString]},
  )
  posts->Array.get(0)
}

let usePostQuery = uri => {
  let client = ListQueryContext.useAppviewClient()
  let keyUri = uri->Option.getOr("")
  ReactQuery.useEnabledQuery({
    queryKey: \"RQKEY"(keyUri),
    queryFn: async () => {
      let uri = switch uri {
      | Some(uri) if uri !== "" => uri
      | _ => JsExn.throw(JsError.make("[unreachable] No URI provided"))
      }
      switch await fetchPost(client, uri) {
      | Some(post) => post
      | None => JsExn.throw(JsError.make("No data"))
      }
    },
    enabled: keyUri !== "",
  })
}

let precachePost = (queryClient, uri, post: Post.t) =>
  queryClient->ReactQuery.setQueryData(\"RQKEY"(uri), post)->ignore

type postInput = {uri: string}
type postsInput = {uris: array<string>}

let useGetPost = () => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useAppviewClient()
  React.useCallback2(
    JsPromise.assimilatedAsync(async ({uri}: postInput) =>
      queryClient->ReactQuery.fetchQuery({
        queryKey: \"RQKEY"(uri),
        queryFn: async () =>
          switch await fetchPost(client, uri) {
          | Some(post) => post
          | None => JsExn.throw(JsError.make("useGetPost: post not found"))
          },
      })
    ),
    (queryClient, client),
  )
}

let useGetPosts = () => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useAppviewClient()
  React.useCallback2(
    JsPromise.assimilatedAsync(async ({uris}: postsInput) =>
      queryClient->ReactQuery.fetchQuery({
        queryKey: \"RQKEY"(uris->Array.join(",")),
        queryFn: async () => {
          let {posts} = await client->Client.call(getPosts, {uris: uris})
          posts
        },
      })
    ),
    (queryClient, client),
  )
}
