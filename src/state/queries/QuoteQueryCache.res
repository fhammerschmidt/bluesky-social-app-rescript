module Post = RescriptAtproto.PostView

type page = {posts: array<Post.t>, cursor: option<string>}
type sort = [#latest | #top]
let root = "post-quotes"
let key = (uri, sort: sort) => [root, uri, sort :> string]

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external detached: LexiconBindings.schema<unknown> = "viewDetached"

let isDetached = post => {
  let embed = Post.embed(post)
  switch LexiconBindings.asType(LexiconBindings.quoteEnvelope, embed) {
  | Nullable.Value(envelope) => LexiconBindings.isType(detached, envelope.record)
  | _ => false
  }
}

// Keep the stable observer select function; deduplicate before detached filtering.
let select = (data: ReactQuery.infiniteData<page>) => {
  let seen = Set.make()
  ObjectSpread.copyUpdate(data, () => {
    let pages =
      data.pages
      ->Array.map(page =>
        ObjectSpread.copyUpdate(
          page,
          () => {
            let posts = page.posts->Array.filter(
              post => {
                let uri = Post.uri(post)
                if seen->Set.has(uri) {
                  false
                } else {
                  seen->Set.add(uri)
                  true
                }
              },
            )
            {"posts": posts}
          },
        )
      )
      ->Array.map(page =>
        ObjectSpread.copyUpdate(
          page,
          () => {"posts": page.posts->Array.filter(post => !isDetached(post))},
        )
      )
    {"pages": pages}
  })
}

let cachedPosts = (entries, pick) =>
  NativeControl.flatMapGenerator(
    () => entries->Array.asIterable,
    ((_, data)) =>
      switch data {
      | Nullable.Value(data) if JsValue.isTruthy(ReactQuery.infinitePages(data)) =>
        NativeControl.flatMapGenerator(
          () => data.pages->Array.asIterable,
          page => NativeControl.flatMapGenerator(() => page.posts->Array.asIterable, pick),
        )
      | _ => []->Array.asIterable
      },
  )

let queryEntries = (client): array<(
  ReactQuery.queryKey,
  Nullable.t<ReactQuery.infiniteData<page>>,
)> => client->ReactQuery.getQueriesData({queryKey: [root]})

let profilesInPost = (did, post) =>
  NativeControl.flatMapGenerator(
    () =>
      [
        () => Post.authorDid(post) === did ? [PostModeration.author(post)] : [],
        () =>
          switch QueryPostViews.getEmbeddedPost(Post.embed(post)) {
          | Some(quoted) if LexiconBindings.quotedAuthor(quoted)->ProfileModeration.did === did => [
              LexiconBindings.quotedAuthor(quoted),
            ]
          | _ => []
          },
      ]->Array.asIterable,
    factory => factory()->Array.asIterable,
  )

let findAllProfilesInQueryData = (client, did) =>
  NativeControl.generate(() => cachedPosts(queryEntries(client), profilesInPost(did, ...)))

let postsInPost = (atUri, post) =>
  NativeControl.flatMapGenerator(
    () =>
      [
        () => QueryPostViews.matchesPost(atUri, post) ? [post] : [],
        () =>
          switch QueryPostViews.getEmbeddedPost(Post.embed(post)) {
          | Some(quoted) if QueryPostViews.matchesQuote(atUri, quoted) => [
              QueryPostViews.embedViewRecordToPostView(quoted),
            ]
          | _ => []
          },
      ]->Array.asIterable,
    factory => factory()->Array.asIterable,
  )

let findAllPostsInQueryData = (client, uri) =>
  NativeControl.generate(() => {
    let entries = queryEntries(client)
    let atUri = RescriptAtproto.AtUri.make(uri)
    cachedPosts(entries, postsInPost(atUri, ...))
  })
