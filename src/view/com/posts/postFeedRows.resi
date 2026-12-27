type item = FeedPostTypes.item
type slice = FeedPostTypes.slice
type page

@tag("type")
type row =
  | @as("loading") Loading({key: string})
  | @as("empty") EmptyRow({key: string})
  | @as("error") Error({key: string})
  | @as("loadMoreError") LoadMoreError({key: string})
  | @as("refreshError") RefreshError({key: string, error: JsError.t})
  | @as("feedShutdownMsg") FeedShutdownMsg({key: string})
  | @as("description") Description({key: string, value: SdkRichText.t})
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

type feedRow = row

type feedback = {item: item, feedContext: Nullable.t<string>, reqId: Nullable.t<string>}
let getItemsForFeedback: feedRow => array<feedback>
let isThreadParentAt: (array<'a>, float) => bool
let isThreadChildAt: (array<'a>, float) => bool

let appendSliceRows: (
  array<row>,
  slice,
  float,
  Nullable.t<float>,
  array<string>,
  Set.t<string>,
) => unit

let appendVideoRows: (array<row>, array<page>, float, Nullable.t<string>, array<string>) => unit

type data
type trendingIndices = {topics: float, accounts: float, videos: float}
type ageAssuranceBannerState = {visible: bool}

type input = {
  description: Nullable.t<SdkRichText.t>,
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

@get external pages: data => array<page> = "pages"
@get external slices: page => array<slice> = "slices"
@get external cursor: page => Nullable.t<string> = "cursor"
let phase: (input, bool) => phase
let appendInterstitials: (array<row>, input, feedKind, composerPrompt, float) => unit
let plan: (input, phase, (array<row>, data, feedKind) => unit) => array<row>
let planLegacy: input => array<row>

@get external items: slice => array<item> = "items"
@get external itemKey: item => string = "_reactKey"
@get external post: item => RescriptAtproto.PostView.t = "post"
@get external feedPostUri: slice => string = "feedPostUri"
@get external sliceForRow: row => slice = "slice"
@get external indexInSlice: row => float = "indexInSlice"
@get external rowKey: row => string = "key"
@get external videoItems: row => array<item> = "items"
let getPostPosition: (array<row>, string) => option<float>
