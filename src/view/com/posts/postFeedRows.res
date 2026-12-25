// Pure row construction shared by the independent feed screens. Keep the
// cached SDK objects intact; rows hold their original slices and items.
type item
type slice
type page
type feedback = {item: item, feedContext: Nullable.t<string>, reqId: Nullable.t<string>}

@tag("type")
type row =
  | @as("loading") Loading({key: string})
  | @as("empty") EmptyRow({key: string})
  | @as("error") Error({key: string})
  | @as("loadMoreError") LoadMoreError({key: string})
  | @as("refreshError") RefreshError({key: string, error: JsError.t})
  | @as("feedShutdownMsg") FeedShutdownMsg({key: string})
  | @as("description") Description({key: string, value: Bindings.RichText.t})
  | @as("videoGridRowPlaceholder") VideoGridRowPlaceholder({key: string})
  | @as("interstitialFollows") InterstitialFollows({key: string})
  | @as("interstitialProgressGuide") InterstitialProgressGuide({key: string})
  | @as("interstitialFeedTrendingTopics")
  InterstitialFeedTrendingTopics({key: string, feedSliceIndex: float})
  | @as("interstitialTrendingVideos") InterstitialTrendingVideos({key: string})
  | @as("ageAssuranceBanner") AgeAssuranceBanner({key: string})
  | @as("composerPrompt") ComposerPrompt({key: string})
  | @as("liveEventFeedsAndTrendingBanner") LiveEventFeedsAndTrendingBanner({key: string})
  | @as("gap") Gap({key: string, cursor: Nullable.t<string>, isOpen: bool})
  | @as("sliceItem") SliceItem({key: string, slice: slice, indexInSlice: float, showReplyTo: bool})
  | @as("sliceViewFullThread") SliceViewFullThread({key: string, uri: string})
  | @as("showLessFollowup") ShowLessFollowup({key: string})
  | @as("fallbackMarker") FallbackMarker({key: string})
  | @as("videoGridRow")
  VideoGridRow({
      key: string,
      items: array<item>,
      sourceFeedUri: Nullable.t<string>,
      feedContexts: array<Nullable.t<string>>,
      reqIds: array<Nullable.t<string>>,
    })

// Feedback is called for every list row; only these two kinds contribute.
type feedRow
@get external rowKind: feedRow => string = "type"
@get external rowSlice: feedRow => slice = "slice"
@get external rowItems: feedRow => array<item> = "items"
@get external rowContexts: feedRow => array<Nullable.t<string>> = "feedContexts"
@get external rowReqIds: feedRow => array<Nullable.t<string>> = "reqIds"
@get external items: slice => array<item> = "items"
@get external sliceKey: slice => string = "_reactKey"
@get external context: slice => Nullable.t<string> = "feedContext"
@get external reqId: slice => Nullable.t<string> = "reqId"
@get external feedPostUri: slice => string = "feedPostUri"
@get external isFallback: slice => bool = "isFallbackMarker"
@get external isIncomplete: slice => bool = "isIncompleteThread"
@get external itemUri: item => string = "uri"
@get external itemKey: item => string = "_reactKey"
@get external post: item => RescriptAtproto.PostView.t = "post"
@get external parentAuthor: item => Nullable.t<RescriptAtproto.PostView.author> = "parentAuthor"
@get external slices: page => array<slice> = "slices"
@get_index external itemAt: (array<item>, float) => Nullable.t<item> = ""
@get external length: array<'a> => float = "length"
@send external hasPressedUri: (Set.t<string>, Nullable.t<string>) => bool = "has"

let getItemsForFeedback = row =>
  if rowKind(row) == "sliceItem" {
    rowSlice(row)
    ->items
    ->Bindings.JsArray.map(item => {
      item,
      feedContext: context(rowSlice(row)),
      reqId: reqId(rowSlice(row)),
    })
  } else if rowKind(row) == "videoGridRow" {
    rowItems(row)->Bindings.JsArray.mapWithIndex((item, index) => {
      item,
      feedContext: rowContexts(row)->Array.getUnsafe(index),
      reqId: rowReqIds(row)->Array.getUnsafe(index),
    })
  } else {
    []
  }

let isThreadParentAt = (arr, index) =>
  if length(arr) == 1.0 {
    false
  } else {
    index < length(arr) - 1.0
  }

let isThreadChildAt = (arr, index) => length(arr) != 1.0 && index > 0.0

let authorDid = item => RescriptAtproto.PostView.author(post(item)).did

let sliceItem = (pressedUris, slice, index, key, showReplyTo) => {
  let uri = switch itemAt(items(slice), index) {
  | Nullable.Value(item) => Nullable.make(itemUri(item))
  | _ => Nullable.undefined
  }
  if pressedUris->hasPressedUri(uri) {
    ShowLessFollowup({key: key})
  } else {
    SliceItem({key, slice, indexInSlice: index, showReplyTo})
  }
}

let appendSliceRows = (
  rows,
  slice,
  index: float,
  lastFetchedAt: Nullable.t<float>,
  blockedAuthors,
  pressedUris,
) => {
  if isFallback(slice) {
    rows
    ->Array.push(
      FallbackMarker({
        key: `sliceFallbackMarker-${Bindings.JsValue.toString(index)}-${Bindings.JsValue.toString(
            lastFetchedAt,
          )}`,
      }),
    )
    ->ignore
  } else if (
    items(slice)->Bindings.JsArray.some(item => blockedAuthors->Array.includes(authorDid(item)))
  ) {
    ()
  } else if isIncomplete(slice) && length(items(slice)) >= 3.0 {
    let beforeLast = length(items(slice)) - 2.0
    let last = length(items(slice)) - 1.0
    rows
    ->Array.push(
      sliceItem(
        pressedUris,
        slice,
        0.0,
        itemKey(items(slice)->Bindings.JsArray.getAtNumber(0.0)),
        false,
      ),
    )
    ->ignore
    rows
    ->Array.push(
      SliceViewFullThread({
        key: `${sliceKey(slice)}-viewFullThread`,
        uri: itemUri(items(slice)->Bindings.JsArray.getAtNumber(0.0)),
      }),
    )
    ->ignore
    let key = itemKey(items(slice)->Bindings.JsArray.getAtNumber(beforeLast))
    let parentDid = switch parentAuthor(items(slice)->Bindings.JsArray.getAtNumber(beforeLast)) {
    | Nullable.Value(author) => Nullable.make(author.did)
    | _ => Nullable.undefined
    }
    let showReplyTo =
      parentDid !== Nullable.make(authorDid(items(slice)->Bindings.JsArray.getAtNumber(beforeLast)))
    rows->Array.push(sliceItem(pressedUris, slice, beforeLast, key, showReplyTo))->ignore
    rows
    ->Array.push(
      sliceItem(
        pressedUris,
        slice,
        last,
        itemKey(items(slice)->Bindings.JsArray.getAtNumber(last)),
        false,
      ),
    )
    ->ignore
  } else {
    let i = ref(0.0)
    while i.contents < length(items(slice)) {
      let key = itemKey(items(slice)->Bindings.JsArray.getAtNumber(i.contents))
      rows->Array.push(sliceItem(pressedUris, slice, i.contents, key, i.contents == 0.0))->ignore
      i := i.contents + 1.0
    }
  }
}

let appendVideoRows = (
  output,
  pages: array<page>,
  columns: float,
  sourceFeedUri,
  blockedAuthors,
) => {
  let videos = []
  for page of pages {
    for slice of slices(page) {
      switch items(slice)->Bindings.JsArray.findRaw(item => itemUri(item) == feedPostUri(slice)) {
      | Nullable.Value(item)
        if Bindings.JsValue.isTruthy(item) &&
        LexiconBindings.isType(
          LexiconBindings.videoView,
          RescriptAtproto.PostView.embed(post(item)),
        ) &&
        !(blockedAuthors->Array.includes(authorDid(item))) =>
        videos->Array.push({item, feedContext: context(slice), reqId: reqId(slice)})->ignore
      | _ => ()
      }
    }
  }
  let rows = []
  let index = ref(0.0)
  while index.contents < length(videos) {
    let video = videos->Bindings.JsArray.getAtNumber(index.contents)
    let rowItem = {item: video.item, feedContext: video.feedContext, reqId: video.reqId}
    if Float.mod(index.contents, columns) == 0.0 {
      rows->Array.push([rowItem])->ignore
    } else {
      rows->Bindings.JsArray.getAtNumber(length(rows) - 1.0)->Array.push(rowItem)->ignore
    }
    index := index.contents + 1.0
  }
  for row of rows {
    output
    ->Array.push(
      VideoGridRow({
        key: row->Bindings.JsArray.map(r => itemKey(r.item))->Bindings.JsArray.join("-"),
        items: row->Bindings.JsArray.map(r => r.item),
        sourceFeedUri,
        feedContexts: row->Bindings.JsArray.map(r => r.feedContext),
        reqIds: row->Bindings.JsArray.map(r => r.reqId),
      }),
    )
    ->ignore
  }
}

// The two Home forks choose when data is ready independently. Their common
// list decorations consume a settled phase rather than a bag of UI flags.
type data
type trendingIndices = {topics: float, accounts: float, videos: float}
type ageAssuranceBannerState = {visible: bool}

type input = {
  description: Nullable.t<Bindings.RichText.t>,
  isFetched: bool,
  isError: bool,
  isEmpty: bool,
  lastFetchedAt: Nullable.t<float>,
  data: Nullable.t<data>,
  feed: string,
  feedType: string,
  feedUriOrActorDid: Nullable.t<string>,
  feedTab: Nullable.t<string>,
  hasSession: bool,
  showProgressInterstitial: Nullable.t<bool>,
  trendingVideoDisabled: bool,
  videoGridColumns: float,
  isVideoFeed: bool,
  areVideoFeedsEnabled: bool,
  hasPressedShowLessUris: Set.t<string>,
  ageAssuranceBannerState: ageAssuranceBannerState,
  isCurrentFeedAtStartupSelected: bool,
  blockedOrMutedAuthors: array<string>,
  trendingIndices: trendingIndices,
}

type phase = AwaitingFetch | EmptyError | Empty | Content(data) | FetchedWithoutData

type feedKind = Following | Discover | Profile | Other
type composerPrompt = ShowComposerPrompt | SuppressComposerPrompt

@module("#/lib/constants") external discoverFeedUri: string = "DISCOVER_FEED_URI"

@module("#/lib/constants")
external knownShutdownFeeds: array<Nullable.t<string>> = "KNOWN_SHUTDOWN_FEEDS"

@get external pages: data => array<page> = "pages"
@get external cursor: page => Nullable.t<string> = "cursor"
@get external visible: ageAssuranceBannerState => bool = "visible"
@get external topics: trendingIndices => float = "topics"
@get external accounts: trendingIndices => float = "accounts"
@get external videos: trendingIndices => float = "videos"

let classifyFeed = input =>
  if input.feedType == "following" {
    Following
  } else if input.feedUriOrActorDid === Nullable.make(discoverFeedUri) {
    Discover
  } else if (
    input.feedType == "author" &&
      (input.feedTab === Nullable.make("posts_and_author_threads") ||
      input.feedTab === Nullable.make("posts_with_replies") ||
      input.feedTab === Nullable.make("posts_and_replies_only"))
  ) {
    Profile
  } else {
    Other
  }

let phase = (input, settled) =>
  if !settled {
    AwaitingFetch
  } else if input.isError && input.isEmpty {
    EmptyError
  } else if input.isEmpty {
    Empty
  } else {
    switch input.data {
    | Nullable.Value(data) if Bindings.JsValue.isTruthy(data) => Content(data)
    | _ => FetchedWithoutData
    }
  }

// Keep the original lazy per-slice reads. Some feed rows are skipped by
// moderation, but their position still counts for interstitial placement.
let indexedKey = (prefix, index: float) => `${prefix}-${Bindings.JsValue.toString(index)}`

let interstitialKey = (input, index: float) =>
  `interstitial-${Bindings.JsValue.toString(index)}-${Bindings.JsValue.toString(
      input.lastFetchedAt,
    )}`

let appendComposerPrompt = (rows, index) =>
  rows->Array.push(ComposerPrompt({key: indexedKey("composerPrompt", index)}))->ignore

let appendInterstitials = (rows, input, kind, composerPrompt, index: float) => {
  if input.hasSession {
    switch kind {
    | Discover =>
      if index == 0.0 {
        if Bindings.JsValue.isTruthy(input.showProgressInterstitial) {
          rows->Array.push(InterstitialProgressGuide({key: interstitialKey(input, index)}))->ignore
        } else if input.isCurrentFeedAtStartupSelected && visible(input.ageAssuranceBannerState) {
          rows
          ->Array.push(AgeAssuranceBanner({key: indexedKey("ageAssuranceBanner", index)}))
          ->ignore
        }
        rows
        ->Array.push(
          LiveEventFeedsAndTrendingBanner({
            key: indexedKey("liveEventFeedsAndTrendingBanner", index),
          }),
        )
        ->ignore
        if (
          input.hasSession &&
          (input.feedUriOrActorDid === Nullable.make(discoverFeedUri) || input.feed == "following")
        ) {
          appendComposerPrompt(rows, index)
        }
      } else if index == topics(input.trendingIndices) {
        rows
        ->Array.push(
          InterstitialFeedTrendingTopics({
            key: indexedKey("interstitialFeedTrendingTopics", index),
            feedSliceIndex: index,
          }),
        )
        ->ignore
      } else if index == videos(input.trendingIndices) {
        if input.areVideoFeedsEnabled && !input.trendingVideoDisabled {
          rows->Array.push(InterstitialTrendingVideos({key: interstitialKey(input, index)}))->ignore
        }
      } else if index == accounts(input.trendingIndices) {
        rows->Array.push(InterstitialFollows({key: interstitialKey(input, index)}))->ignore
      }
    | Following =>
      if index == 0.0 && input.hasSession && composerPrompt == ShowComposerPrompt {
        appendComposerPrompt(rows, index)
      }
    | Profile =>
      if index == 5.0 {
        rows->Array.push(InterstitialFollows({key: interstitialKey(input, index)}))->ignore
      }
    | Other =>
      if index == 0.0 && input.isCurrentFeedAtStartupSelected {
        rows->Array.push(AgeAssuranceBanner({key: indexedKey("ageAssuranceBanner", index)}))->ignore
      }
    }
  }
}

// The original description row is the one row whose key precedes its tag.
@obj
external descriptionRow: (
  ~key: string,
  ~\"type": [#description],
  ~value: Bindings.RichText.t,
) => row = ""

let plan = (input, phase, appendContent) => {
  let kind = classifyFeed(input)
  let rows = []
  if knownShutdownFeeds->Array.includes(input.feedUriOrActorDid) {
    rows->Array.push(FeedShutdownMsg({key: "feedShutdownMsg"}))->ignore
  }
  switch phase {
  | AwaitingFetch =>
    rows
    ->Array.push(
      input.isVideoFeed
        ? VideoGridRowPlaceholder({key: "videoGridRowPlaceholder"})
        : Loading({key: "loading"}),
    )
    ->ignore
  | EmptyError => rows->Array.push(Error({key: "error"}))->ignore
  | Empty => rows->Array.push(EmptyRow({key: "empty"}))->ignore
  | Content(data) => appendContent(rows, data, kind)
  | FetchedWithoutData => ()
  }
  switch phase {
  | AwaitingFetch => ()
  | _ if input.isError && !input.isEmpty =>
    rows->Array.push(LoadMoreError({key: "loadMoreError"}))->ignore
  | _ => ()
  }
  switch input.description {
  | Nullable.Value(description) if Bindings.JsValue.isTruthy(Bindings.RichText.text(description)) =>
    rows->Array.unshift(
      descriptionRow(~key="description", ~\"type"=#description, ~value=description),
    )
  | _ => ()
  }
  rows
}

let planLegacy = input => {
  plan(input, phase(input, input.isFetched), (rows, data, kind) => {
    if input.isVideoFeed {
      appendVideoRows(
        rows,
        pages(data),
        input.videoGridColumns,
        input.feedUriOrActorDid,
        input.blockedOrMutedAuthors,
      )
    } else {
      let sliceIndex = ref(-1.0)
      for page of pages(data) {
        for slice of slices(page) {
          sliceIndex := sliceIndex.contents + 1.0
          appendInterstitials(rows, input, kind, ShowComposerPrompt, sliceIndex.contents)
          appendSliceRows(
            rows,
            slice,
            sliceIndex.contents,
            input.lastFetchedAt,
            input.blockedOrMutedAuthors,
            input.hasPressedShowLessUris,
          )
        }
      }
    }
  })
}

// The legacy API's kind argument was unused: only sliceItem keys locate a row.
@get external sliceForRow: row => slice = "slice"
@get external indexInSlice: row => float = "indexInSlice"
@get external rowKey: row => string = "key"
@get external videoItems: row => array<item> = "items"

let getPostPosition = (rows, key) => {
  let rowIndex = rows->Array.findIndex(row =>
    switch row {
    | SliceItem({key: rowKey}) => rowKey == key
    | _ => false
    }
  )
  if rowIndex < 0 {
    None
  } else {
    let position = ref(0.0)
    let i = ref(0.0)
    while i.contents < Int.toFloat(rowIndex) && i.contents < length(rows) {
      switch rows->Bindings.JsArray.getAtNumber(i.contents) {
      | SliceItem({indexInSlice}) if indexInSlice == 0.0 => position := position.contents + 1.0
      | VideoGridRow({items}) => position := position.contents + length(items)
      | _ => ()
      }
      i := i.contents + 1.0
    }
    Some(position.contents)
  }
}
