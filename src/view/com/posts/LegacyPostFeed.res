module Style = NativeStyle
module Query = ReactQuery.SelectedInfinite
type postFeedRef = {refreshFeed: unit => promise<unit>}

type props = {
  feed: string,
  description?: SdkRichText.t,
  feedParams?: LegacyPostFeedTypes.params,
  ignoreFilterFor?: string,
  style?: Style.t,
  enabled?: bool,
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

// The two feeds use differently parameterized query pages but share the
// exact cached slice records. The row planner reads only their common fields.
external planData: LegacyPostFeedTypes.data => PostFeedRows.data = "%identity"

@module("#/state/cache/profileShadow")
external usePostAuthorShadowFilter: option<array<LegacyPostFeedTypes.page>> => array<string> =
  "usePostAuthorShadowFilter"

@module("#/state/queries/LegacyPostFeedQuery")
external queryKey: (string, option<LegacyPostFeedTypes.params>) => ReactQuery.queryKey = "RQKEY"

@get external isPageFillLimited: LegacyPostFeedQuery.result => bool = "isPageFillLimited"

let getItemsForFeedback = PostFeedRows.getItemsForFeedback
let isThreadParentAt = PostFeedRows.isThreadParentAt
let isThreadChildAt = PostFeedRows.isThreadChildAt

@get external rawRef: props => ReactRef.t<postFeedRef> = "ref"

@react.componentWithProps
let component = (props: props) => {
  let {
    feed,
    ?description,
    ?feedParams,
    ?ignoreFilterFor,
    ?style,
    ?enabled,
    ?pollInterval,
    ?disablePoll,
    ?scrollElRef,
    ?onScrolledDownChange,
    ?onHasNew,
    renderEmptyState,
    ?renderEndOfFeed,
    ?testID,
    ?headerOffset,
    ?progressViewOffset,
    ?desktopFixedHeightOffset,
    ?listHeaderComponent,
    ?extraData,
    ?savedFeedConfig,
    initialNumToRender: ?initialNumToRenderOverride,
    ?isVideoFeed,
  } = props
  let headerOffset = headerOffset->Option.getOr(0.)
  let isVideoFeed = isVideoFeed->Option.getOr(false)
  let analytics = PostUi.useAnalytics()
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let queryClient = ReactQuery.useQueryClient()
  let {currentAccount, hasSession} = SessionContexts.useSession()
  let initialNumToRender = FeedRootUi.useInitialNumToRender()
  let feedFeedback = FeedFeedback.useFeedFeedbackContext()
  let (isPTRing, setIsPTRing) = ReactState.useBoolState(false)
  let lastFetchRef = React.useRef(Date.now())
  let (feedType, feedUriOrActorDid, feedTab) = FeedRootUi.feedParts(feed)
  let videoGridColumns = PostFeedVideoGridRow.useVideoGridColumns()
  let {rightNavVisible} = RescriptUi.useLayoutBreakpoints()
  let areVideoFeedsEnabled = AppEnv.isNative
  let trendingIndices = FeedRootUi.useTrendingIndices(analytics)
  let (
    hasPressedShowLessUris,
    setHasPressedShowLessUris,
  ) = ReactState.useLazyDataDispatchState(() => Set.make())
  let onPressShowLess = React.useCallback0((interaction: FeedFeedbackQueue.interaction) => {
    switch interaction.item {
    | Nullable.Value(uri) if JsValue.isTruthy(uri) =>
      let uri = RescriptAtproto.Identifiers.uriToString(uri)
      ReactState.dispatchUpdate(setHasPressedShowLessUris)(prev => {
        let next = Set.fromArray(Set.values(prev)->IteratorObject.asIterable->Array.fromIterable)
        Set.add(next, uri)->ignore
        next
      })
      NativeApi.LayoutAnimation.configureNext(NativeApi.LayoutAnimation.easeInEaseOut)
    | _ => ()
    }
  })
  let feedCacheKey = feedParams->Option.flatMap(params => params.feedCacheKey)
  let opts: LegacyPostFeedQuery.opts = React.useMemo2(
    (): LegacyPostFeedQuery.opts => {?enabled, ?ignoreFilterFor},
    (enabled, ignoreFilterFor),
  )
  let query = LegacyPostFeedQuery.usePostFeedQuery(feed, feedParams, Some(opts))
  let data = Query.selectedInfiniteData(query)
  let isFetching = Query.selectedIsFetching(query)
  let isFetched = Query.selectedIsFetched(query)
  let isError = Query.selectedIsError(query)
  let error = Query.selectedRawError(query)
  let refetch = Query.selectedRefetch(query)
  let hasNextPage = Query.selectedHasNextPage(query)
  let isPageFillLimited = isPageFillLimited(query)
  let isFetchingNextPage = Query.selectedIsFetchingNextPage(query)
  let fetchNextPage = Query.selectedFetchNextPage(query)
  let topPage = data->Option.flatMap(data => data.pages->Array.get(0))
  let lastFetchedAt = topPage->Option.map(page => page.fetchedAt)
  let isEmpty = React.useMemo2(() =>
    !isFetching &&
    !(
      data
      ->Option.map(data => data.pages->Array.some(page => page.slices->Array.length > 0))
      ->Option.getOr(false)
    )
  , (isFetching, data))
  React.useEffect1(() => {
    switch lastFetchedAt {
    | Some(at) if JsValue.isTruthy(at) => lastFetchRef.current = at
    | _ => ()
    }
    None
  }, [lastFetchedAt])

  // An empty cursor-bearing query is still being topped up by auto-pagination.
  let checkForNew = FeedRootUi.useNonReactiveCallback(
    NativeControl.createSelectedAwaitFinallyGuard(() =>
      switch (topPage, onHasNew) {
      | (Some(top), Some(onHasNew))
        if !isFetching &&
        !(isEmpty && hasNextPage) &&
        enabled === Some(true) &&
        disablePoll !== Some(true) =>
        if feedUriOrActorDid === Some(FeedRootUi.discoverFeedUri) {
          onHasNew(true)
          None
        } else {
          Some({
            start: () => LegacyPostFeedQuery.pollLatest(Some(top)),
            onSuccess: found =>
              if found === Some(true) {
                if isEmpty {
                  refetch()->ignore
                } else {
                  onHasNew(true)
                }
              },
            onFailure: reason =>
              if !FeedRootUi.isNetworkError(reason) {
                FeedRootUi.logWarn(
                  "Poll latest failed",
                  {feed, message: JsPromise.stringify(reason)},
                )
              },
            onFinally: () => (),
          })
        }
      | _ => None
      }
    ),
  )
  let isScrolledDownRef = React.useRef(false)
  let handleScrolledDownChange = isScrolledDown => {
    isScrolledDownRef.current = isScrolledDown
    onScrolledDownChange->Option.forEach(callback => callback(isScrolledDown))
  }
  let myDid = currentAccount->Option.map(account => account.did)->Option.getOr("")
  let onPostCreated = React.useCallback3(() => {
    if (
      !isScrolledDownRef.current &&
      (feed === "following" || feed === "author|" ++ myDid ++ "|posts_and_author_threads")
    ) {
      ReactQuery.invalidateQueries(queryClient, {queryKey: queryKey(feed, None)})->ignore
    }
  }, (queryClient, feed, myDid))
  React.useEffect1(() => Some(FeedRootUi.listenPostCreated(onPostCreated)), [onPostCreated])
  React.useEffect4(() => {
    if enabled === Some(true) && disablePoll !== Some(true) {
      let timeSinceFirstLoad = Date.now() - lastFetchRef.current
      if isEmpty || timeSinceFirstLoad > FeedRootUi.checkLatestAfter {
        checkForNew()->ignore
      }
    }
    None
  }, (enabled, isEmpty, disablePoll, checkForNew))
  FeedRootUi.useAppForegroundPoll(pollInterval, checkForNew)

  let followProgressGuide = ProgressGuide.useProgressGuide(#"follow-10")
  let followAndLikeProgressGuide = ProgressGuide.useProgressGuide(#"like-10-and-follow-7")
  let showProgressInterstitial = if (
    Option.isSome(followProgressGuide) || Option.isSome(followAndLikeProgressGuide)
  ) {
    Nullable.make(!rightNavVisible)
  } else {
    Nullable.undefined
  }
  let {trendingVideoDisabled} = TrendingPreferences.useTrendingSettings()
  let ageAssuranceBannerState = AgeAssuranceDismissibleFeedBanner.useInternalState()
  let selectedFeed = SelectedFeed.useSelectedFeed()
  let (isCurrentFeedAtStartupSelected, _) = ReactState.useBoolState(
    selectedFeed === Nullable.make(feed),
  )
  let blockedOrMutedAuthors = usePostAuthorShadowFilter(
    if String.startsWith(feed, "author|") {
      None
    } else {
      data->Option.map(data => data.pages)
    },
  )

  // Preserve the original List data identity: production React Compiler
  // rejects the lowered ref JSX, and an unrelated render otherwise replans rows.
  let feedItems = ReactState.useMemo21(() =>
    PostFeedRows.planLegacy({
      description: Nullable.fromOption(description),
      isFetched,
      isError,
      isEmpty,
      lastFetchedAt: Nullable.fromOption(lastFetchedAt),
      data: Nullable.fromOption(data->Option.map(planData)),
      feed,
      feedType,
      feedUriOrActorDid: Nullable.fromOption(feedUriOrActorDid),
      feedTab: Nullable.fromOption(feedTab),
      hasSession,
      showProgressInterstitial,
      trendingVideoDisabled,
      videoGridColumns: Int.toFloat(videoGridColumns),
      isVideoFeed,
      areVideoFeedsEnabled,
      hasPressedShowLessUris,
      ageAssuranceBannerState: (ageAssuranceBannerState :> PostFeedRows.ageAssuranceBannerState),
      isCurrentFeedAtStartupSelected,
      blockedOrMutedAuthors,
      trendingIndices,
    })
  , (
    description,
    isFetched,
    isError,
    isEmpty,
    lastFetchedAt,
    data,
    feed,
    feedType,
    feedUriOrActorDid,
    feedTab,
    hasSession,
    showProgressInterstitial,
    trendingVideoDisabled,
    videoGridColumns,
    isVideoFeed,
    areVideoFeedsEnabled,
    hasPressedShowLessUris,
    ageAssuranceBannerState,
    isCurrentFeedAtStartupSelected,
    blockedOrMutedAuthors,
    trendingIndices,
  ))

  let refreshFeed = NativeControl.createSelectedAwaitGuard(() =>
    if enabled === Some(true) {
      PostUi.metric(
        analytics,
        "feed:refresh",
        dict{
          "feedType": JsValue.toUnknown(feedType),
          "feedUrl": JsValue.toUnknown(feed),
          "reason": JsValue.toUnknown("pull-to-refresh"),
        },
      )
      Some({
        start: () =>
          StructuredQueryKey.truncateAndInvalidate(queryClient, queryKey(feed, feedParams)),
        onSuccess: () => onHasNew->Option.forEach(callback => callback(false)),
        onFailure: reason => FeedRootUi.logError("Failed to refresh posts feed", {message: reason}),
      })
    } else {
      None
    }
  )
  let onRefresh = async () => {
    setIsPTRing(true)
    await refreshFeed()
    setIsPTRing(false)
  }
  ReactState.useImperativeHandleEveryRenderRef(rawRef(props), () => {refreshFeed: refreshFeed})
  let onEndReached = ReactState.useMemo8(() =>
    NativeControl.createSelectedAwaitGuard(() =>
      if !isFetching && hasNextPage && !isError {
        PostUi.metric(
          analytics,
          "feed:endReached",
          dict{
            "feedType": JsValue.toUnknown(feedType),
            "feedUrl": JsValue.toUnknown(feed),
            "itemCount": JsValue.toUnknown(feedItems->Array.length),
          },
        )
        Some({
          start: () => fetchNextPage(),
          onSuccess: () => (),
          onFailure: reason => FeedRootUi.logError("Failed to load more posts", {message: reason}),
        })
      } else {
        None
      }
    )
  , (
    analytics,
    isFetching,
    hasNextPage,
    isError,
    fetchNextPage,
    feed,
    feedType,
    feedItems->Array.length,
  ))
  let onPressTryAgain = React.useCallback2(() => {
    refetch()->ignore
    onHasNew->Option.forEach(callback => callback(false))
  }, (refetch, onHasNew))
  let onPressRetryLoadMore = React.useCallback1(() => fetchNextPage()->ignore, [fetchNextPage])
  let renderItem = ReactState.useCallback14(({item, index}: FeedRootUi.rowInfo) =>
    PostFeedRender.renderLegacy(
      {
        renderEmptyState,
        isPageFillLimited,
        feed,
        error: ?(error->Nullable.toOption),
        onPressTryAgain,
        ?savedFeedConfig,
        translate,
        onPressRetryLoadMore,
        feedType,
        ?feedUriOrActorDid,
        feedTab: ?FeedRootUi.authorFilter(feedTab),
        ?feedCacheKey,
        onPressShowLess,
        theme,
      },
      item,
      index,
    )
  , (
    renderEmptyState,
    isPageFillLimited,
    feed,
    error,
    onPressTryAgain,
    savedFeedConfig,
    translate,
    onPressRetryLoadMore,
    feedType,
    feedUriOrActorDid,
    feedTab,
    feedCacheKey,
    onPressShowLess,
    theme,
  ))
  let shouldRenderPageFillLimit = isPageFillLimited && !isEmpty && !isFetching && !isError
  let shouldRenderEndOfFeed =
    !hasNextPage &&
    !isPageFillLimited &&
    !isEmpty &&
    !isFetching &&
    !isError &&
    Option.isSome(renderEndOfFeed)
  let bottomBarOffset = FeedRootUi.useBottomBarOffset()
  let footer = React.useCallback6(() =>
    PostFeedRender.renderFooter({
      isFetchingNextPage,
      shouldRenderPageFillLimit,
      shouldRenderEndOfFeed,
      ?renderEndOfFeed,
      headerOffset,
      bottomBarOffset,
    })
  , (
    isFetchingNextPage,
    shouldRenderPageFillLimit,
    shouldRenderEndOfFeed,
    renderEndOfFeed,
    headerOffset,
    bottomBarOffset,
  ))
  let liveNowConfig = LiveNowState.useLiveNowConfig()
  let seenActorWithStatusRef = React.useRef(Set.make())
  let seenPostUrisRef = React.useRef(Set.make())
  let seenPerPostUrisRef = React.useRef(Set.make())
  let getPostPosition = FeedRootUi.useNonReactiveCallback((_, key) =>
    PostFeedRows.getPostPosition(feedItems, key)
  )
  let onItemSeen = React.useCallback5(item => {
    feedFeedback.onItemSeen(item)
    PostFeedImpressions.track(
      {
        feedFeedback,
        feed,
        liveNowConfig,
        getPostPosition,
        ax: analytics,
        seenActorWithStatusRef,
        seenPostUrisRef,
        seenPerPostUrisRef,
      },
      item,
    )
  }, (feedFeedback, feed, liveNowConfig, getPostPosition, analytics))
  <NativeView ?testID ?style>
    <FeedRootUi.List
      testID=?{FeedRootUi.listTestID(testID)}
      ref=?scrollElRef
      data=feedItems
      keyExtractor=PostFeedRows.rowKey
      renderItem
      footer
      header=?listHeaderComponent
      refreshing=isPTRing
      onRefresh={() => onRefresh()->ignore}
      headerOffset
      ?progressViewOffset
      contentContainerStyle={FeedRootUi.contentStyle()}
      onScrolledDownChange=handleScrolledDownChange
      onEndReached={() => onEndReached()->ignore}
      onEndReachedThreshold=2.
      removeClippedSubviews=true
      ?extraData
      desktopFixedHeight={FeedRootUi.fixedHeight(desktopFixedHeightOffset)}
      initialNumToRender={initialNumToRenderOverride->Option.getOr(initialNumToRender)}
      windowSize=9.
      maxToRenderPerBatch={AppEnv.isIos ? 5. : 1.}
      updateCellsBatchingPeriod=40.
      onItemSeen
    />
  </NativeView>
}

let make = React.memo(component)
let \"PostFeed" = make
