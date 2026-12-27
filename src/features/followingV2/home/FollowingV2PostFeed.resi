type postFeedRef = {refresh: unit => promise<unit>}

type props = {
  feed: string,
  description?: SdkRichText.t,
  feedParams?: V2PostFeedTypes.params,
  ignoreFilterFor?: string,
  style?: NativeStyle.t,
  enabled?: bool,
  isActive?: bool,
  pollInterval?: float,
  disablePoll?: bool,
  scrollElRef?: FeedRootUi.listRef,
  onHasNew?: bool => unit,
  onScrolledDownChange?: bool => unit,
  renderEmptyState: unit => React.element,
  renderEndOfFeed?: unit => React.element,
  testID?: string,
  headerOffset?: float,
  progressViewOffset?: float,
  desktopFixedHeightOffset?: float,
  @as("ListHeaderComponent") listHeaderComponent?: unit => React.element,
  extraData?: dict<unknown>,
  savedFeedConfig?: RescriptAtproto.SavedFeed.t,
  initialNumToRender?: float,
  isVideoFeed?: bool,
  lastFetchDate?: unit => float,
  ref?: ReactRef.t<postFeedRef>,
}

let getItemsForFeedback: PostFeedRows.feedRow => array<PostFeedRows.feedback>
let isThreadParentAt: (array<'a>, float) => bool
let isThreadChildAt: (array<'a>, float) => bool
let make: React.component<props>
let \"PostFeed": React.component<props>
