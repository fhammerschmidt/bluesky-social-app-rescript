module Client = RescriptAtproto.Client
module Post = RescriptAtproto.PostView

type page = {
  posts: array<Post.t>,
  cursor?: string,
  hitsTotal?: float,
  detectedQueryLanguages?: array<string>,
}

type keyInput = {query: string, sort?: string, filters?: SearchParams.filters, topic?: string}
type sort = [#top | #latest]

type options = {
  query: string,
  sort?: sort,
  enabled?: bool,
  filters?: SearchParams.filters,
  topic?: string,
}

let root = "search-posts"

let searchPostsV2QueryKey = ({query, ?sort, ?filters, ?topic}: keyInput) => (
  root,
  query,
  sort,
  filters,
  topic,
)

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external searchPosts: Client.method<SearchPostsParams.v2Params, page> = "searchPostsV2"

type apiOverrides = {
  query: option<string>,
  topics: option<array<string>>,
  limit: float,
  cursor: option<string>,
  sort: option<string>,
  allTime: bool,
}

type selectArgs = {isSearchingSpecificUser: bool, moderationOpts: option<ProfileModeration.options>}

type lastRun = {
  data: ReactQuery.infiniteData<page>,
  args: selectArgs,
  result: ReactQuery.infiniteData<page>,
}

let specificUser = /from:(\w+)/

let filter = (filters, key) =>
  filters->Option.flatMap(filters => SearchParams.readFilter(filters, key)->Nullable.toOption)

let select = (
  data: ReactQuery.infiniteData<page>,
  args: selectArgs,
  lastRun: React.ref<option<lastRun>>,
) => {
  if args.isSearchingSpecificUser {
    data
  } else {
    let reusedPages = []
    switch lastRun.current {
    | Some(previous)
      if previous.args.isSearchingSpecificUser === args.isSearchingSpecificUser &&
        previous.args.moderationOpts === args.moderationOpts =>
      for index in 0 to data.pages->Array.length - 1 {
        switch (data.pages->Array.get(index), previous.data.pages->Array.get(index)) {
        | (Some(page), Some(oldPage)) if page === oldPage =>
          reusedPages->Array.push(previous.result.pages->Array.getUnsafe(index))->ignore
        | _ => break
        }
      }
    | _ => ()
    }
    let result = ObjectSpread.copyUpdate(data, () => {
      ReactQuery.pages: Array.concat(
        reusedPages,
        data.pages
        ->Array.slice(~start=reusedPages->Array.length)
        ->Array.map(page =>
          ObjectSpread.copyUpdate(
            page,
            () => {
              posts: page.posts->Array.filter(
                post =>
                  !(
                    PostModeration.moderatePost(post, args.moderationOpts->Option.getUnsafe)
                    ->ProfileModeration.ui("contentList")
                    ->ProfileModeration.filter
                  ),
              ),
            },
          )
        ),
      ),
    })
    lastRun.current = Some({data, args, result})
    result
  }
}

let useSearchPostsV2Query = ({query, ?sort, ?enabled, ?filters, ?topic}: options) => {
  let client = SessionContexts.useAppviewClient()
  let moderationOpts = ModerationOptions.useModerationOpts()
  let author = filter(filters, #author)
  let from = filter(filters, #from)
  let selectArgs = React.useMemo4(() => {
    isSearchingSpecificUser: specificUser->RegExp.test(query) ||
    JsValue.isTruthy(author) ||
    from === Some("me"),
    moderationOpts,
  }, (query, author, from, moderationOpts))
  let lastRun = React.useRef(None)
  let rawSort = sort->Option.map(value => (value :> string))
  ReactQuery.useInfiniteQuery({
    queryKey: searchPostsV2QueryKey({query, sort: ?rawSort, ?filters, ?topic}),
    queryFn: async ({pageParam}) => {
      let embedded = SearchPostsParams.extractSearchPostsParams(query)
      let q = SearchPostsParams.q(embedded)
      let built = SearchPostsParams.buildSearchPostsV2Filters(
        embedded,
        Nullable.fromOption(filters),
      )
      let finalQuery = SearchPostsParams.appendFromMe(q, from === Some("me"))
      let params = ObjectSpread.copyUpdate(built, (): apiOverrides => {
        query: JsValue.isTruthy(topic) && !JsValue.isTruthy(finalQuery) ? None : Some(finalQuery),
        topics: topic->Option.filter(JsValue.isTruthy)->Option.map(value => [value]),
        limit: 25.,
        cursor: pageParam,
        sort: sort === Some(#latest) ? Some("recent") : rawSort,
        allTime: true,
      })
      await client->Client.call(searchPosts, params)
    },
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    enabled: enabled->Option.getOr(JsValue.isTruthy(moderationOpts)),
    select: React.useCallback1(data => select(data, selectArgs, lastRun), [selectArgs]),
  })
}

let findAllPostsInQueryData = (client, uri) =>
  NativeControl.generate(() => {
    let entries: array<(ReactQuery.queryKey, Nullable.t<ReactQuery.infiniteData<page>>)> =
      client->ReactQuery.getQueriesData({queryKey: [root]})
    let atUri = RescriptAtproto.AtUri.make(uri)
    NativeControl.flatMapGenerator(
      () => entries->Array.asIterable,
      ((_, data)) =>
        switch data {
        | Nullable.Value(data) if JsValue.isTruthy(data.ReactQuery.pages) =>
          NativeControl.flatMapGenerator(
            () => data.pages->Array.asIterable,
            page =>
              NativeControl.flatMapGenerator(
                () => page.posts->Array.asIterable,
                FeedItemLookup.postsInPost(atUri, ...),
              ),
          )
        | _ => []->Array.asIterable
        },
    )
  })
