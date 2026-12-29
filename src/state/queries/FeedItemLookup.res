module Post = RescriptAtproto.PostView

let parent = (item: FeedApiTypes.item) =>
  FeedApiTypes.replyOf(item)->Option.flatMap(reply =>
    LexiconBindings.asType(LexiconBindings.postView, reply.parent)->Nullable.toOption
  )

let rootPost = (item: FeedApiTypes.item) =>
  FeedApiTypes.replyOf(item)->Option.flatMap(reply =>
    LexiconBindings.asType(LexiconBindings.postView, reply.root)->Nullable.toOption
  )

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

let postsInItem = (atUri, item: FeedApiTypes.item) =>
  NativeControl.flatMapGenerator(
    () => [() => Some(item.post), () => parent(item), () => rootPost(item)]->Array.asIterable,
    factory =>
      switch factory() {
      | Some(post) => postsInPost(atUri, post)
      | None => []->Array.asIterable
      },
  )

let matchingAuthor = (did, post) =>
  Post.authorDid(post) === did ? [PostModeration.author(post)] : []

let profilesInItem = (did, item: FeedApiTypes.item) =>
  NativeControl.flatMapGenerator(
    () =>
      [
        () => matchingAuthor(did, item.post),
        () =>
          switch QueryPostViews.getEmbeddedPost(Post.embed(item.post)) {
          | Some(quoted) if LexiconBindings.quotedAuthor(quoted)->ProfileModeration.did === did => [
              LexiconBindings.quotedAuthor(quoted),
            ]
          | _ => []
          },
        () => parent(item)->Option.map(matchingAuthor(did, ...))->Option.getOr([]),
        () => rootPost(item)->Option.map(matchingAuthor(did, ...))->Option.getOr([]),
      ]->Array.asIterable,
    factory => factory()->Array.asIterable,
  )
