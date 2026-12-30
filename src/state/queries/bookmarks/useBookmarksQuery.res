module PostView = RescriptAtproto.PostView
module Client = RescriptAtproto.Client

type subject = {uri: string, cid: string}
type bookmark = {createdAt: string, subject: subject, item: unknown}
type page = {bookmarks: array<bookmark>, cursor: option<string>}
type cacheData = {pageParams: array<unknown>, pages: array<page>}
type params = {cursor: option<string>}
type deleteParams = {uri: string}

@module("#/lexicons") @scope(("app", "bsky", "bookmark"))
external getBookmarks: Client.method<params, page> = "getBookmarks"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external postViewSchema: LexiconBindings.schema<PostView.t> = "postView"

@get external itemAsPost: bookmark => PostView.t = "item"
@get external rawPages: cacheData => array<page> = "pages"

let bookmarksQueryKeyRoot = "bookmarks"
let createBookmarksQueryKey = () => [bookmarksQueryKeyRoot]

let useBookmarksQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useInfiniteQuery({
    queryKey: createBookmarksQueryKey(),
    queryFn: async ({pageParam}) => await Client.call(client, getBookmarks, {cursor: pageParam}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
  })
}

let truncateAndInvalidate = JsPromise.assimilatedAsync(async queryClient => {
  queryClient
  ->ReactQuery.setQueriesData({queryKey: createBookmarksQueryKey()}, data =>
    switch data {
    | Nullable.Value(data) if JsValue.isTruthy(data) =>
      Nullable.make({
        pageParams: JsArray.slice(data.pageParams, 0.0, 1.0),
        pages: JsArray.slice(data.pages, 0.0, 1.0),
      })
    | _ => data
    }
  )
  ->ignore
  ReactQuery.invalidateQueries(queryClient, {queryKey: createBookmarksQueryKey()})
})

let optimisticallySaveBookmark = async (queryClient, post) => {
  queryClient
  ->ReactQuery.setQueriesData({queryKey: createBookmarksQueryKey()}, data =>
    switch data {
    | Nullable.Value(data) if JsValue.isTruthy(data) =>
      let pages = JsArray.mapWithIndex(data.pages, (page, index) =>
        if index == 0 {
          PostView.setType(post, #"app.bsky.feed.defs#postView")
          let bookmark = {
            createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
            subject: {uri: PostView.uri(post), cid: PostView.cid(post)},
            item: JsValue.toUnknown(post),
          }
          let bookmarks = [bookmark]
          for existing of page.bookmarks {
            bookmarks->Array.push(existing)->ignore
          }
          JsObject.copyWithOverrides(page, dict{"bookmarks": JsValue.toUnknown(bookmarks)})
        } else {
          page
        }
      )
      Nullable.make(JsObject.copyWithOverrides(data, dict{"pages": JsValue.toUnknown(pages)}))
    | _ => data
    }
  )
  ->ignore
}

let optimisticallyDeleteBookmark = async (queryClient, {uri}) => {
  queryClient
  ->ReactQuery.setQueriesData({queryKey: createBookmarksQueryKey()}, data =>
    switch data {
    | Nullable.Value(data) if JsValue.isTruthy(data) =>
      let pages = JsArray.map(data.pages, page =>
        JsObject.copyWithOverrides(
          page,
          dict{
            "bookmarks": JsValue.toUnknown(
              JsArray.filter(page.bookmarks, bookmark => bookmark.subject.uri != uri),
            ),
          },
        )
      )
      Nullable.make(JsObject.copyWithOverrides(data, dict{"pages": JsValue.toUnknown(pages)}))
    | _ => data
    }
  )
  ->ignore
}

// Preserve the two suspension points: a matched direct post is yielded before
// the quoted post is even read, and a query/page is read only when reached.
let postsInBookmark = (bookmark, atUri) =>
  if !LexiconBindings.isType(postViewSchema, bookmark.item) {
    []->Array.asIterable
  } else {
    NativeControl.flatMapGenerator(
      () =>
        [
          () =>
            QueryPostViews.matchesPost(atUri, itemAsPost(bookmark)) ? [itemAsPost(bookmark)] : [],
          () =>
            switch QueryPostViews.getEmbeddedPost(PostView.embed(itemAsPost(bookmark))) {
            | Some(quoted)
              if JsValue.isTruthy(quoted) && QueryPostViews.matchesQuote(atUri, quoted) => [
                QueryPostViews.embedViewRecordToPostView(quoted),
              ]
            | _ => []
            },
        ]->Array.asIterable,
      factory => factory()->Array.asIterable,
    )
  }

let findAllPostsInQueryData = (queryClient, uri) =>
  NativeControl.generate(() => {
    let queryDatas: array<(ReactQuery.queryKey, Nullable.t<cacheData>)> =
      queryClient->ReactQuery.getQueriesData({queryKey: createBookmarksQueryKey()})
    let atUri = RescriptAtproto.AtUri.make(uri)
    NativeControl.flatMapGenerator(
      () => queryDatas->Array.asIterable,
      entry => {
        let pair = JsArray.babelPair(entry)
        // The production Babel destructure also reads the unused query key.
        JsObject.getOwnValue(pair, String("0"))->ignore
        let (_, data) = pair
        switch data {
        | Nullable.Value(data) if JsValue.isTruthy(rawPages(data)) =>
          NativeControl.flatMapGenerator(
            () => rawPages(data)->Array.asIterable,
            page =>
              NativeControl.flatMapGenerator(
                () => page.bookmarks->Array.asIterable,
                bookmark => postsInBookmark(bookmark, atUri),
              ),
          )
        | _ => []->Array.asIterable
        }
      },
    )
  })

@get external itemAsUnavailable: bookmark => PostView.unavailable = "item"

type bookmarkItem = Post(PostView.t) | Unavailable(PostView.unavailable)

let classifyBookmark = bookmark =>
  if LexiconBindings.isType(LexiconBindings.notFoundPost, bookmark.item) {
    Some(Unavailable(itemAsUnavailable(bookmark)))
  } else if LexiconBindings.isType(postViewSchema, bookmark.item) {
    Some(Post(itemAsPost(bookmark)))
  } else {
    None
  }
