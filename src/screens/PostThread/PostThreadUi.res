type listMethods
type offset = {offset: float}
type nativeOffset = {animated: bool, offset: float}
@send external scrollToOffset: (listMethods, offset) => unit = "scrollToOffset"
@send external scrollToNativeOffset: (listMethods, nativeOffset) => unit = "scrollToOffset"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"

@get external sourceInfo: PostSource.postSource => Nullable.t<FeedSourceInfo.t> = "feedSourceInfo"

@module("#/features/feedFeedback/postSource")
external feedItemFromPostSource: PostSource.postSource => FeedFeedback.feedItem =
  "feedItemFromPostSource"

@module("#/lib/hooks/useSetPostTitle")
external useSetPostTitle: Nullable.t<ProfileModeration.view> => unit = "useSetPostTitle"

@module("#/lib/hooks/usePostViewTracking")
external usePostViewTracking: [#PostThreadItem] => RescriptAtproto.PostView.t => unknown =
  "usePostViewTracking"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

type viewMetric = {
  uri: string,
  authorDid: string,
  isReply: bool,
  logContext: [#Post],
  feedDescriptor: Nullable.t<string>,
}

@send
external viewMetric: (PostUi.analytics, @as(json`"post:view"`) _, viewMetric) => unit = "metric"

@module("#/alf") external webCallback: (unit => unit) => Nullable.t<unit => unit> = "web"
@module("#/alf") external nativeCallback: (unit => unit) => Nullable.t<unit => unit> = "native"

type platformCallbacks = {
  web: Nullable.t<unit => unit>,
  @as("default") default_: Nullable.t<unit => unit>,
}

@module("#/alf")
external platformCallbacks: platformCallbacks => Nullable.t<unit => unit> = "platform"

type platformHeight = {web: Nullable.t<float>, @as("default") default_: Nullable.t<float>}
@module("#/alf") external platformHeight: platformHeight => Nullable.t<float> = "platform"

type maintainPosition = {minIndexForVisible: float}

module List = {
  type props = {
    ref: React.ref<Nullable.t<listMethods>>,
    data: array<ThreadPaging.item>,
    renderItem: PostThreadModel.row => React.element,
    keyExtractor: ThreadPaging.item => string,
    onContentSizeChange: Nullable.t<unit => unit>,
    onStartReached: unit => unit,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    onStartReachedThreshold: float,
    onItemSeen: ThreadPaging.item => unit,
    maintainVisibleContentPosition: maintainPosition,
    disableVirtualization: bool,
    desktopFixedHeight: bool,
    sideBorders: bool,
    @as("ListFooterComponent") listFooterComponent: React.element,
    initialNumToRender: int,
    windowSize: float,
    maxToRenderPerBatch: float,
    updateCellsBatchingPeriod: float,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

module ListFooter = {
  type props = {height: Nullable.t<float>, style: NativeStyle.t}
  @module("#/components/Lists") external make: React.component<props> = "ListFooter"
}

@obj
external headerDropdownProps: (
  ~sort: HeaderDropdown.sort,
  ~setSort: HeaderDropdown.sort => unit,
  ~view: HeaderDropdown.view,
  ~setView: HeaderDropdown.view => unit,
) => HeaderDropdown.props = ""

@obj
external threadErrorProps: (
  ~error: JsPromise.reason,
  ~onRetry: unit => promise<unknown>,
) => ThreadError.props = ""

@send
external sendInteractionResult: (FeedFeedback.state, FeedFeedbackQueue.interaction) => unknown =
  "sendInteraction"
