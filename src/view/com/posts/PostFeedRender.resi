type mode = Legacy | FollowingV2

type context = {
  renderEmptyState: unit => React.element,
  isPageFillLimited: bool,
  feed: string,
  error?: JsPromise.reason,
  onPressTryAgain: unit => unit,
  savedFeedConfig?: RescriptAtproto.SavedFeed.t,
  translate: Lingui.descriptor => string,
  onPressRetryLoadMore: unit => unit,
  feedType: string,
  feedUriOrActorDid?: string,
  feedTab?: VideoFeedSource.authorFilter,
  feedCacheKey?: [#discover | #explore],
  onPressShowLess: FeedFeedbackQueue.interaction => unit,
  theme: RescriptUi.theme,
}

let render: (mode, context, PostFeedRows.row, float) => React.element
let renderLegacy: (context, PostFeedRows.row, float) => React.element

type footerProps = {
  isFetchingNextPage: bool,
  shouldRenderPageFillLimit: bool,
  shouldRenderEndOfFeed: bool,
  renderEndOfFeed?: unit => React.element,
  headerOffset: float,
  bottomBarOffset: float,
}

let renderFooter: footerProps => React.element

@get external presentationRecord: FeedPostTypes.item => PostPresentationUi.postRecord = "record"

@get
external presentationParent: FeedPostTypes.item => Nullable.t<PostRepliedTo.profile> =
  "parentAuthor"

@get
external presentationNumbering: FeedPostTypes.item => option<ThreadItemPostNumber.numbering> =
  "postNumbering"
