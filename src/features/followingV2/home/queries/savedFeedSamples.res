// Independent batches from saved feeds. The generation belongs to Following's
// original fetch order, not its current top or the sampler's cache.
type pageParam = {cursors: dict<Null.t<string>>, offset?: int}
type samplesPage = {cursors: dict<Null.t<string>>, offset: int, feed: array<FeedApiTypes.item>}
type keyParams = {feeds: array<string>, generation: option<float>}
type props = {enabled: bool, pages: option<array<V2PostFeedTypes.page>>}
type sampleResult = {feed: string, cursor: Null.t<string>, samples: array<FeedApiTypes.item>}
type sourceReason = {@as("$type") tag: [#reasonFeedSource], uri: string, href: string}
type sourceOverride = {@as("__source") source: sourceReason}
type itemKey = {@as("_reactKey") reactKey: string}
type sliceKey = {@as("_reactKey") reactKeyForSlice: string, items: array<FeedPostSelection.item>}

let feedsPerPage = 3
let postsPerFeed = 10.
let maxAgeMs = 86_400_000.

let \"RQKEY" = (params: keyParams) => (PostFeedDescriptor.root, "v2|samples", params)

// Interleave lists in feed order, one item per list per round.
let alternate = lists => {
  let out = []
  let longest = Math.Int.maxMany(lists->Array.map(Array.length))
  for index in 0 to longest - 1 {
    for list of Array.asIterable(lists) {
      switch list->Array.get(index) {
      | Some(item) => out->Array.push(item)
      | None => ()
      }
    }
  }
  out
}

let cursorOf = (cursors, feed) => cursors->Dict.get(feed)->Option.flatMap(Null.toOption)

let fetchSamples = async (client, feeds, userInterests, {cursors, ?offset}: pageParam) => {
  let offset = switch offset {
  | Some(offset) => offset
  | None => Math.floor(Math.random() * Int.toFloat(feeds->Array.length))->Int.fromFloat
  }
  let read = Set.make()
  for index in 0 to Math.Int.min(feedsPerPage, feeds->Array.length) - 1 {
    let feed = feeds->Array.getUnsafe(Int.mod(offset + index, feeds->Array.length))
    if cursors->Dict.get(feed) !== Some(Null.null) {
      read->Set.add(feed)->ignore
    }
  }
  let minIndexedAt = Date.now() - maxAgeMs
  let results = await Promise.all(
    read
    ->Set.toArray
    ->Array.map(async feed => {
      let cursor = cursorOf(cursors, feed)
      try {
        let api = CustomFeedApi.makeV2({client, feedParams: {feed: feed}, userInterests})
        let response = await api.fetch({cursor, limit: postsPerFeed})
        let source = {tag: #reasonFeedSource, uri: feed, href: UrlHelpers.feedUriToHref(feed)}

        (
          {
            feed,
            cursor: switch response.cursor {
            | Some(next) if next !== "" && Some(next) !== cursor => Null.make(next)
            | _ => Null.null
            },
            samples: response.feed
            ->Array.filter(item =>
              RescriptAtproto.PostView.indexedAt(item.post)->Date.fromString->Date.getTime >
                minIndexedAt
            )
            ->Array.map(item =>
              ObjectSpread.copyUpdate(item, (): sourceOverride => {source: source})
            ),
          }: sampleResult
        )
      } catch {
      | _ => {feed, cursor: Null.null, samples: []}
      }
    }),
  )
  let withSamples = results->Array.filter(result => result.samples->Array.length !== 0)

  (
    {
      cursors: ObjectSpread.copyUpdate(cursors, () =>
        results->Array.map(result => (result.feed, result.cursor))->Dict.fromArray
      ),
      offset: Int.mod(offset + feedsPerPage, feeds->Array.length),
      feed: withSamples->Array.length >= 2
        ? alternate(withSamples->Array.map(result => result.samples))
        : [],
    }: samplesPage
  )
}

let keySample = (slice: FeedPostSelection.t) =>
  ObjectSpread.copyUpdate(slice, (): sliceKey => {
    reactKeyForSlice: `sample|${slice.reactKey}`,
    items: slice.items->Array.map(item =>
      ObjectSpread.copyUpdate(item, (): itemKey => {reactKey: `sample|${item.reactKey}`})
    ),
  })

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => ReactQuery.fullQueryResult<PreferenceQueries.response> =
  "usePreferencesQuery"

@module("#/state/queries") @scope("STALE") external staleInfinity: float = "INFINITY"

type raw = {pages: array<samplesPage>, pageParams: array<pageParam>}

let useSavedFeedSamples = ({enabled, pages}: props) => {
  let preferences = usePreferencesQuery()->ReactQuery.fullData
  let moderationOpts = ModerationOptions.useModerationOpts()
  let feedTuners = FeedTuners.useFeedTuners("following")
  let client = ListQueryContext.useAppviewClient()
  let userInterests = V2PostFeedApi.aggregateUserInterests(preferences)
  let feeds = switch preferences {
  | Some(preferences) if preferences.feedViewPrefs.mergeFeedEnabled === Some(true) =>
    preferences.savedFeeds
    ->Array.filter(feed => RescriptAtproto.SavedFeed.kind(feed) === "feed")
    ->Array.map(RescriptAtproto.SavedFeed.value)
  | _ => []
  }
  let sampled = pages->Option.map(MixSamples.pagesInSampleOrder)->Option.getOr([])
  let generation = sampled->Array.get(0)->Option.map(page => page.fetchedAt)
  let isOn = feeds->Array.length >= 2
  let isEnabled = enabled && isOn && generation !== None && moderationOpts !== None
  let query = ReactQuery.SelectedInfinite.useSelectedInfiniteQuery({
    enabled: isEnabled,
    staleTime: staleInfinity,
    queryKey: \"RQKEY"({feeds, generation}),
    queryFn: ({pageParam}) =>
      fetchSamples(client, feeds, userInterests, pageParam->Option.getUnsafe),
    initialPageParam: Some({cursors: dict{}}),
    getNextPageParam: page =>
      feeds->Array.some(feed => page.cursors->Dict.get(feed) !== Some(Null.null))
        ? Some({cursors: page.cursors, offset: page.offset})
        : None,
    select: ({pages}: raw) => {
      let tuner = FeedTuner.make(feedTuners)
      pages->Array.map(page =>
        FeedTuner.tune(tuner, page.feed, false)
        ->Array.filterMap(slice =>
          PostFeed.toFeedPostSlice(slice, {moderationOpts: moderationOpts->Option.getUnsafe})
        )
        ->Array.map(keySample)
      )
    },
  })
  let data = ReactQuery.SelectedInfinite.selectedInfiniteData(query)
  let hasNextPage = ReactQuery.SelectedInfinite.selectedHasNextPage(query)
  let isFetchingNextPage = ReactQuery.SelectedInfinite.selectedIsFetchingNextPage(query)
  let fetchNextPage = ReactQuery.SelectedInfinite.selectedFetchNextPage(query)
  let wanted = sampled->Array.length + 1
  React.useEffect6(() => {
    switch data {
    | Some(data)
      if isEnabled && data->Array.length < wanted && hasNextPage && !isFetchingNextPage =>
      fetchNextPage()->ignore
    | _ => ()
    }
    None
  }, (isEnabled, data, wanted, hasNextPage, isFetchingNextPage, fetchNextPage))
  // Background views retain samples already fetched.
  isOn ? data : None
}
