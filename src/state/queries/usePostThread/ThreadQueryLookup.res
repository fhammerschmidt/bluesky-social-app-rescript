open ThreadQueryModel

type cacheData = {thread: array<apiItem>}

@module("#/state/queries/usePostThread/types")
external postThreadQueryKeyRoot: string = "postThreadQueryKeyRoot"

@module("#/env") external isWeb: bool = "IS_WEB"

@module("#/state/queries/util")
external didOrHandleUriMatches: (RescriptAtproto.AtUri.t, RescriptAtproto.PostView.t) => bool =
  "didOrHandleUriMatches"

@module("#/state/queries/util")
external quotedMatches: (RescriptAtproto.AtUri.t, LexiconBindings.quotedRecord) => bool =
  "didOrHandleUriMatches"

@module("#/state/queries/util")
external getEmbeddedPost: unknown => Nullable.t<LexiconBindings.quotedRecord> = "getEmbeddedPost"

@module("#/state/queries/util")
external embedViewRecordToPostView: LexiconBindings.quotedRecord => RescriptAtproto.PostView.t =
  "embedViewRecordToPostView"

let queryData = entry => {
  // Native production Babel uses its tuple helper; web retains native
  // destructuring and therefore consumes the entry's iterator.
  if isWeb {
    JsArray.readIterablePairSecond(entry)
  } else {
    let pair = JsArray.babelPair(entry)
    JsObject.getOwnValue(pair, JsObject.String("0"))->ignore
    JsArray.pairSecond(pair)
  }
}

let entries = queryClient =>
  ReactQuery.getQueriesData(queryClient, {queryKey: [postThreadQueryKeyRoot]})

let threadRows = entry =>
  switch queryData(entry) {
  | Nullable.Value(data) if JsValue.isTruthy(data) => data.thread->Array.asIterable
  | _ => []->Array.asIterable
  }

let postsInItem = (item: apiItem, atUri) =>
  if LexiconBindings.isType(postSchema, item.value) {
    // The quote must not be read until a yielded direct match is resumed.
    NativeControl.flatMapGenerator(
      () =>
        [
          () =>
            didOrHandleUriMatches(atUri, checkedPostValue(item).post)
              ? [checkedPostValue(item).post]
              : [],
          () =>
            switch getEmbeddedPost(RescriptAtproto.PostView.embed(checkedPostValue(item).post)) {
            | Nullable.Value(quote) if JsValue.isTruthy(quote) && quotedMatches(atUri, quote) => [
                embedViewRecordToPostView(quote),
              ]
            | _ => []
            },
        ]->Array.asIterable,
      factory => factory()->Array.asIterable,
    )
  } else {
    []->Array.asIterable
  }

let findAllPostsInQueryData = (queryClient, uri) =>
  NativeControl.generate(() => {
    let atUri = RescriptAtproto.AtUri.make(uri)
    let queryDatas = entries(queryClient)
    NativeControl.flatMapGenerator(
      () => queryDatas->Array.asIterable,
      entry =>
        NativeControl.flatMapGenerator(() => threadRows(entry), item => postsInItem(item, atUri)),
    )
  })

let knownLikers = item =>
  switch RescriptAtproto.PostView.viewer(checkedPostValue(item).post) {
  | Nullable.Value(viewer) =>
    switch PostModeration.knownLikers(viewer) {
    | Nullable.Value(likers) =>
      PostModeration.knownLikerActors(likers)->Nullable.toOption->Option.getOr([])
    | _ => []
    }
  | _ => []
  }

let profilesInItem = (item: apiItem, did) =>
  if LexiconBindings.isType(postSchema, item.value) {
    NativeControl.flatMapGenerator(
      () =>
        [
          () =>
            RescriptAtproto.PostView.authorDid(checkedPostValue(item).post) === did
              ? [PostModeration.author(checkedPostValue(item).post)]->Array.asIterable
              : []->Array.asIterable,
          () =>
            NativeControl.flatMapGenerator(
              () => knownLikers(item)->Array.asIterable,
              actor => (ProfileModeration.did(actor) === did ? [actor] : [])->Array.asIterable,
            ),
          () =>
            switch getEmbeddedPost(RescriptAtproto.PostView.embed(checkedPostValue(item).post)) {
            | Nullable.Value(quote)
              if JsValue.isTruthy(quote) &&
              ProfileModeration.did(LexiconBindings.quotedAuthor(quote)) === did =>
              [LexiconBindings.quotedAuthor(quote)]->Array.asIterable
            | _ => []->Array.asIterable
            },
        ]->Array.asIterable,
      factory => factory(),
    )
  } else {
    []->Array.asIterable
  }

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.generate(() => {
    let queryDatas = entries(queryClient)
    NativeControl.flatMapGenerator(
      () => queryDatas->Array.asIterable,
      entry =>
        NativeControl.flatMapGenerator(() => threadRows(entry), item => profilesInItem(item, did)),
    )
  })

type postFinder = (ReactQuery.client, string) => Iterable.t<RescriptAtproto.PostView.t>

@module("#/state/queries/notifications/grouped")
external notificationPosts: postFinder = "findAllPostsInQueryData"

@module("#/state/queries/post-feed")
external feedPosts: postFinder = "findAllPostsInQueryData"

@module("#/state/queries/post-quotes")
external quotedPosts: postFinder = "findAllPostsInQueryData"

@module("#/state/queries/search-posts-v2")
external searchPosts: postFinder = "findAllPostsInQueryData"

@module("#/state/queries/bookmarks/useBookmarksQuery")
external bookmarkedPosts: postFinder = "findAllPostsInQueryData"

@module("#/state/queries/explore-feed-previews")
external explorePosts: postFinder = "findAllPostsInQueryData"

@module("#/state/queries/post-feed")
external feedNumbering: (ReactQuery.client, string) => Nullable.t<ThreadQueryViews.numbering> =
  "findPostNumberingInQueryData"

@module("#/state/queries/explore-feed-previews")
external exploreNumbering: (ReactQuery.client, string) => Nullable.t<ThreadQueryViews.numbering> =
  "findPostNumberingInQueryData"

let getThreadPlaceholderCandidates = (queryClient, uri, postNumbering) =>
  NativeControl.generate(() =>
    NativeControl.flatMapGenerator(
      () =>
        [
          () => findAllPostsInQueryData(queryClient, uri)->IterableIterator.asIterable,
          // Prefer notification cache metrics to stale feed copies.
          () => notificationPosts(queryClient, uri),
          () => feedPosts(queryClient, uri),
          () => quotedPosts(queryClient, uri),
          () => searchPosts(queryClient, uri),
          () => bookmarkedPosts(queryClient, uri),
          () => explorePosts(queryClient, uri),
        ]->Array.asIterable,
      factory =>
        NativeControl.flatMapGenerator(factory, post =>
          [ThreadQueryViews.postViewToThreadPlaceholder(post, postNumbering)]->Array.asIterable
        ),
    )
  )

let getThreadPlaceholder = (queryClient, uri) => {
  let numbering = feedNumbering(queryClient, uri)
  let postNumbering = Nullable.isNullable(numbering)
    ? exploreNumbering(queryClient, uri)
    : numbering
  let partial = ref(Nullable.undefined)
  for item of IterableIterator.asIterable(
    getThreadPlaceholderCandidates(queryClient, uri, postNumbering),
  ) {
    partial := Nullable.make(item)

    // Missing likeCount means the cached view is only partial. Keep searching
    // until a complete post is found, or return the last partial one.
    if !Nullable.isNullable(RescriptAtproto.PostView.likeCount(item.ThreadQueryViews.value.post)) {
      break
    }
  }
  partial.contents
}
