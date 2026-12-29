module Feed = RescriptAtproto.FeedView
module Post = RescriptAtproto.PostView
module Uri = RescriptAtproto.AtUri

let root = "feed-previews"
let key = uris => (root, uris)
let feedKey = feed => ("feed-preview", feed)
let limit = 8. // Display at most six; overfetch for moderation.
@module("#/state/queries") @scope(("STALE", "MINUTES")) external staleThreeMinutes: float = "THREE"
external interestsView: PreferenceQueries.response => FeedRequestHeaders.preferences = "%identity"
@module("#/lib/strings/errors") external cleanError: unknown => string = "cleanError"

let pinnedPostUris = dict{
  // News
  "at://did:plc:kkf4naxqmweop7dv4l2iqqf5/app.bsky.feed.post/3lgh27w2ngc2b": true,
  // Gardening
  "at://did:plc:5rw2on4i56btlcajojaxwcat/app.bsky.feed.post/3kjorckgcwc27": true,
  // Web Development Trending
  "at://did:plc:m2sjv3wncvsasdapla35hzwj/app.bsky.feed.post/3lfaw445axs22": true,
  // Anime & Manga EN
  "at://did:plc:tazrmeme4dzahimsykusrwrk/app.bsky.feed.post/3knxx2gmkns2y": true,
  // Film
  "at://did:plc:2hwwem55ce6djnk6bn62cstr/app.bsky.feed.post/3llhpzhbq7c2g": true,
  // PopSky
  "at://did:plc:lfdf4srj43iwdng7jn35tjsp/app.bsky.feed.post/3lbblgly65c2g": true,
  // Science
  "at://did:plc:hu2obebw3nhfj667522dahfg/app.bsky.feed.post/3kl33otd6ob2s": true,
  // Birds!
  "at://did:plc:ffkgesg3jsv2j7aagkzrtcvt/app.bsky.feed.post/3lbg4r57yk22d": true,
  // Astronomy
  "at://did:plc:xy2zorw2ys47poflotxthlzg/app.bsky.feed.post/3kyzye4lujs2w": true,
  // What's Cooking
  "at://did:plc:geoqe3qls5mwezckxxsewys2/app.bsky.feed.post/3lfqhgvxbqc2q": true,
  // BookSky
  "at://did:plc:geoqe3qls5mwezckxxsewys2/app.bsky.feed.post/3kgrm2rw5ww2e": true,
}

@tag("type")
type item =
  | @as("preview:spacer") Spacer({key: string})
  | @as("preview:loading") Loading({key: string})
  | @as("preview:error") Error({key: string, message: string, error: string})
  | @as("preview:loadMoreError") LoadMoreError({key: string})
  | @as("preview:empty") Empty({key: string})
  | @as("preview:header") Header({key: string, feed: Feed.t})
  | @as("preview:footer") Footer({key: string})
  | @as("preview:sliceItem")
  SliceItem({
      key: string,
      slice: FeedPostTypes.slice,
      indexInSlice: int,
      feed: Feed.t,
      showReplyTo: bool,
      hideTopBorder: bool,
    })
  | @as("preview:sliceViewFullThread") ViewFullThread({key: string, uri: string})

type page = {feed: Feed.t, posts: array<FeedApiTypes.item>}
type result = {query: ReactQuery.infiniteQueryResult<page>, data: array<item>}

let processPage = (page, moderationOpts) => {
  let tuner = FeedTuner.make([])
  let slices = []
  let rowIndex = ref(0)
  for item of FeedTuner.tune(tuner, page.posts, false)->Array.asIterable {
    if item.FeedSlice.isFallbackMarker {
      continue
    }
    let moderations =
      item.items->Array.map(item =>
        PostModeration.moderatePost(item.post, moderationOpts->Option.getUnsafe)
      )
    let visibleItems = item.items->Array.filterWithIndex((_, index) =>
      !(
        moderations
        ->Array.get(index)
        ->Option.mapOr(false, moderation =>
          ProfileModeration.ui(moderation, "contentList")->ProfileModeration.filter
        )
      )
    )
    let slice: FeedPostTypes.slice = {
      reactKey: Feed.uri(page.feed) ++ item.reactKey,
      isFeedPostSlice: true,
      isIncompleteThread: item.isIncompleteThread,
      isFallbackMarker: false,
      feedContext: FeedSlice.feedContext(item),
      reqId: FeedSlice.reqId(item),
      reason: FeedSlice.reason(item),
      feedPostUri: item.feedPostUri,
      items: visibleItems
      ->Array.slice(~start=0, ~end=6)
      ->Array.filter(subItem => !JsValue.isTruthy(pinnedPostUris->Dict.get(Post.uri(subItem.post))))
      ->Array.mapWithIndex((subItem, index) => {
        let uri = Post.uri(subItem.post)
        {
          FeedPostTypes.reactKey: item.reactKey ++ "-" ++ Int.toString(index) ++ "-" ++ uri,
          uri,
          post: subItem.post,
          record: subItem.record,
          postNumbering: subItem.postNumbering,
          moderation: moderations->Array.getUnsafe(index),
          parentAuthor: subItem.parentAuthor,
          isParentBlocked: subItem.isParentBlocked,
          isParentNotFound: subItem.isParentNotFound,
        }
      }),
    }
    let row = (index, showReplyTo, hideTopBorder) => SliceItem({
      key: slice.items->Array.getUnsafe(index)->((item: FeedPostTypes.item) => item.reactKey),
      slice,
      indexInSlice: index,
      feed: page.feed,
      showReplyTo,
      hideTopBorder,
    })
    let length = slice.items->Array.length
    if slice.isIncompleteThread && length >= 3 {
      let beforeLast = length - 2
      let penultimate = slice.items->Array.getUnsafe(beforeLast)
      slices->Array.push(row(0, false, rowIndex.contents === 0))->ignore
      slices
      ->Array.push(
        ViewFullThread({
          key: slice.reactKey ++ "-viewFullThread",
          uri: slice.items->Array.getUnsafe(0)->((item: FeedPostTypes.item) => item.uri),
        }),
      )
      ->ignore
      slices
      ->Array.push(
        row(
          beforeLast,
          penultimate.parentAuthor->Option.map(ProfileModeration.did) !==
            Some(Post.authorDid(penultimate.post)),
          false,
        ),
      )
      ->ignore
      slices->Array.push(row(length - 1, false, false))->ignore
    } else {
      for index in 0 to length - 1 {
        slices->Array.push(row(index, index === 0, index === 0 && rowIndex.contents === 0))->ignore
      }
    }
    rowIndex := rowIndex.contents + 1
  }
  if slices->Array.length > 0 {
    [Header({key: "header-" ++ Feed.uri(page.feed), feed: page.feed})]
    ->Array.concat(slices)
    ->Array.concat([Footer({key: "footer-" ++ Feed.uri(page.feed)})])
  } else {
    []
  }
}

type previewPhase =
  | Disabled
  | Pending
  | EmptyFeed
  | Failed(unknown)
  | Ready(array<page>)
  | LoadMoreFailed
  | FetchedWithoutData

let phase = (~enabled, ~data, ~isFetched, ~isError, ~isPending, ~error) => {
  if !enabled {
    Disabled
  } else {
    let empty =
      !isPending &&
      !(
        data->Option.mapOr(false, data =>
          data.ReactQuery.pages->Array.some(page => page.posts->Array.length > 0)
        )
      )
    if !isFetched {
      Pending
    } else if empty {
      isError ? Failed(error) : EmptyFeed
    } else {
      switch data {
      | Some(data) => Ready(data.pages)
      | None if isError => LoadMoreFailed
      | _ => FetchedWithoutData
      }
    }
  }
}

let useFeedPreviews = (feedsMaybeWithDuplicates, isEnabled) => {
  let feeds = React.useMemo1(
    () =>
      feedsMaybeWithDuplicates->Array.filterWithIndex((feed, index) =>
        index ===
          feedsMaybeWithDuplicates->Array.findIndex(other => Feed.uri(feed) === Feed.uri(other))
      ),
    [feedsMaybeWithDuplicates],
  )
  let uris = feeds->Array.map(Feed.uri)
  let {translate} = Lingui.useLingui()
  let client = SessionContexts.useAppviewClient()
  let queryClient = ReactQuery.useQueryClient()
  let preferences = PreferenceQueries.usePreferencesQuery()->ReactQuery.fullData
  let userInterests = FeedRequestHeaders.aggregateUserInterests(
    preferences->Option.map(interestsView),
  )
  let moderationOpts = ModerationOptions.useModerationOpts()
  let enabled = feeds->Array.length > 0 && isEnabled->Option.getOr(true)
  let processedPageCache = React.useRef(Map.make())
  let query = ReactQuery.useIndexedInfiniteQuery({
    enabled,
    staleTime: staleThreeMinutes,
    queryKey: key(uris),
    queryFn: JsPromise.assimilatedAsync(async input => {
      let feed = feeds->Array.getUnsafe(input.ReactQuery.pageParam)
      let signal = ReactQuery.pageParamSignal(input)
      ReactQuery.fetchCachedQuery(
        queryClient,
        {
          queryKey: feedKey(Feed.uri(feed)),
          staleTime: staleThreeMinutes,
          gcTime: staleThreeMinutes,
          queryFn: async () => {
            let api = CustomFeedApi.make({
              client,
              feedParams: {feed: Feed.uri(feed)},
              userInterests,
            })
            let data = await api.fetch({cursor: None, limit, signal})
            {feed, posts: data.feed}
          },
        },
      )
    }),
    initialPageParam: 0,
    getNextPageParam: (_, _, index) => index + 1 < feeds->Array.length ? Some(index + 1) : None,
  })
  let {data, isFetched, isError, isPending, error} = query
  let items = ReactState.useMemo8(() => {
    let items = []
    switch phase(
      ~enabled,
      ~data=data->Nullable.toOption,
      ~isFetched,
      ~isError,
      ~isPending,
      ~error=JsValue.toUnknown(error),
    ) {
    | Disabled => ()
    | phase =>
      items->Array.push(Spacer({key: "spacer"}))->ignore
      switch phase {
      | Pending => items->Array.push(Loading({key: "loading"}))->ignore
      | EmptyFeed => items->Array.push(Empty({key: "empty"}))->ignore
      | Failed(error) =>
        items
        ->Array.push(
          Error({
            key: "error",
            message: translate(Lingui.msgTag`An error occurred while fetching the feed.`),
            error: cleanError(error),
          }),
        )
        ->ignore
      | LoadMoreFailed => items->Array.push(LoadMoreError({key: "loadMoreError"}))->ignore
      | Ready(pages) =>
        for page of pages->Array.asIterable {
          let processed = switch processedPageCache.current->Map.get(page) {
          | Some(processed) => processed
          | None =>
            let processed = processPage(page, moderationOpts)
            processedPageCache.current->Map.set(page, processed)
            processed
          }
          for row of processed->Array.asIterable {
            items->Array.push(row)->ignore
          }
        }
      | FetchedWithoutData | Disabled => ()
      }
    }
    items
  }, (enabled, data, isFetched, isError, isPending, moderationOpts, translate, error))
  {query, data: items}
}

let entries = (client): array<(ReactQuery.queryKey, Nullable.t<ReactQuery.infiniteData<page>>)> =>
  client->ReactQuery.getQueriesData({queryKey: [root]})

let feedItems = (entries, pick) =>
  NativeControl.flatMapGenerator(
    () => entries->Array.asIterable,
    ((_, data)) =>
      switch data {
      | Nullable.Value(data) if JsValue.isTruthy(data.ReactQuery.pages) =>
        NativeControl.flatMapGenerator(
          () => data.pages->Array.asIterable,
          page => NativeControl.flatMapGenerator(() => page.posts->Array.asIterable, pick),
        )
      | _ => []->Array.asIterable
      },
  )

let findAllPostsInQueryData = (client, uri) =>
  NativeControl.generate(() => {
    let atUri = Uri.make(uri)
    feedItems(entries(client), FeedItemLookup.postsInItem(atUri, ...))
  })

let findAllProfilesInQueryData = (client, did) =>
  NativeControl.generate(() => feedItems(entries(client), FeedItemLookup.profilesInItem(did, ...)))

let findPostNumberingInQueryData = (client, uri) => {
  let atUri = Uri.make(uri)
  let result = ref(None)
  for entry of entries(client)->Array.asIterable {
    let (_, data) = entry
    switch data {
    | Nullable.Value(data) if JsValue.isTruthy(data.ReactQuery.pages) =>
      for page of data.pages->Array.asIterable {
        for slice of FeedSlice.createSlices(page.posts)->Array.asIterable {
          for item of slice.FeedSlice.items->Array.asIterable {
            switch item.postNumbering {
            | Some(numbering) if QueryPostViews.matchesPost(atUri, item.post) =>
              result := Some(numbering)
              break
            | _ => ()
            }
          }
          if result.contents !== None {
            break
          }
        }
        if result.contents !== None {
          break
        }
      }
    | _ => ()
    }
    if result.contents !== None {
      break
    }
  }
  result.contents
}
