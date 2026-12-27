module Style = NativeStyle
module Query = ReactQuery.SelectedInfinite
type pagesOverride = {pages: array<V2PostFeedTypes.page>}
type postFeedRef = {refresh: unit => promise<unit>}

type props = {
  feed: string,
  description?: SdkRichText.t,
  feedParams?: V2PostFeedTypes.params,
  ignoreFilterFor?: string,
  style?: Style.t,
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

// The two feeds use differently parameterized query pages but share the
// exact cached slice records. The row planner reads only their common fields.
external planData: V2PostFeedTypes.data => PostFeedRows.data = "%identity"

@module("#/state/cache/profileShadow")
external usePostAuthorShadowFilter: option<array<V2PostFeedTypes.page>> => array<string> =
  "usePostAuthorShadowFilter"

@module("#/features/followingV2/home/queries/postFeed")
external queryKey: (string, option<V2PostFeedTypes.params>) => ReactQuery.queryKey = "RQKEY"

@get external isPageFillLimited: PostFeed.result => bool = "isPageFillLimited"

let getItemsForFeedback = PostFeedRows.getItemsForFeedback
let isThreadParentAt = PostFeedRows.isThreadParentAt
let isThreadChildAt = PostFeedRows.isThreadChildAt

// Native async returns the peek promise directly or finishes after staging.
@unboxed
type checkReturn = | @as(undefined) NoResult | Pending(JsPromise.nativePromise<option<bool>>)

external nativePoll: promise<option<bool>> => JsPromise.nativePromise<option<bool>> = "%identity"

external adoptCheck: (
  UseNewPostsCheck.trigger => promise<checkReturn>
) => UseNewPostsCheck.trigger => promise<Nullable.t<bool>> = "%identity"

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
    ?isActive,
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
  let isActive = isActive->Option.getOr(false)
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
  let {gtMobile} = RescriptUi.useBreakpoints()
  let videoGridColumns = gtMobile ? 3. : 2.
  let {rightNavVisible} = RescriptUi.useLayoutBreakpoints()
  let areVideoFeedsEnabled = AppEnv.isNative
  let trendingIndices = FeedRootUi.useTrendingIndices(analytics)
  let (hasPressedShowLessUris, onPressShowLess) = FeedRootUi.useShowLess()
  let feedCacheKey = feedParams->Option.flatMap(params => params.feedCacheKey)
  let opts: PostFeed.opts = React.useMemo2(
    (): PostFeed.opts => {?enabled, ?ignoreFilterFor},
    (enabled, ignoreFilterFor),
  )
  let query = PostFeed.usePostFeedQuery(feed, feedParams, Some(opts))
  let feedData = Query.selectedInfiniteData(query)->Option.flatMap(value => value)
  let isFetching = Query.selectedIsFetching(query)
  let isFetched = Query.selectedIsFetched(query)
  let isError = Query.selectedIsError(query)
  let error = Query.selectedRawError(query)
  let hasNextPage = Query.selectedHasNextPage(query)
  let isPageFillLimited = isPageFillLimited(query)
  let isFetchingNextPage = Query.selectedIsFetchingNextPage(query)
  let fetchNextPage = Query.selectedFetchNextPage(query)
  let {createFeedApi} = PostFeed.usePostFeedFetcher(feed)
  let {
    refresh,
    error: refreshError,
    isRefreshing,
    isPending: isRefreshPending,
  } = PostFeed.usePostFeedRefresh(feed, feedParams)
  let samples = SavedFeedSamples.useSavedFeedSamples({
    enabled: enabled !== Some(false) && feed === "following",
    pages: feedData->Option.map(data => data.pages),
  })
  let data = React.useMemo2(() =>
    switch (feedData, samples) {
    | (Some(data), Some(samples)) =>
      Some(
        ObjectSpread.copyUpdate(data, (): pagesOverride => {
          pages: MixSamples.mixSamples(data.pages, samples),
        }),
      )
    | _ => feedData
    }
  , (feedData, samples))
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
  let isAnchored = feed === "following" && Eligibility.isFollowingV2Eligible(analytics)
  let listRest = UseListRest.useListRest(
    UseAnchorCorrectionScrollHandlers.useAnchorCorrectionScrollHandlers(isAnchored),
    isAnchored,
  )
  let prepend = PostFeed.usePostFeedPrepend(
    feed,
    feedParams,
    {
      enabled: isAnchored && enabled !== Some(false),
      topFetchedAt: lastFetchedAt,
      listAtRest: listRest.atRest,
      isRefreshing: isRefreshPending,
    },
  )
  let fillGap = PostFeed.usePostFeedGapFill(feed, feedParams)
  let onFillGap = FeedRootUi.useNonReactiveCallback(cursor => {
    if (
      Some(cursor) ===
        feedData
        ->Option.flatMap(data => data.pages->Array.get(0))
        ->Option.flatMap(page => page.cursor)
    ) {
      prepend.markRead()
    }
    fillGap(cursor)
  })
  let settleAtTop = UseSettleAtTop.useSettleAtTop(
    feed,
    feedParams,
    {
      enabled: isAnchored && enabled !== Some(false),
      onRestAtTop: () => onHasNew->Option.forEach(callback => callback(false)),
    },
  )
  let listOffsetY = Reanimated.useSharedValue(0.)
  let revealTopRef = React.useRef(None)
  let revealTop = FeedRootUi.useNonReactiveCallback(() =>
    FeedRootUi.scrollToTop(scrollElRef, headerOffset, false)
  )
  let refreshToTop = React.useCallback3(async () => {
    switch await refresh() {
    | Some(page) if isAnchored =>
      if lastFetchRef.current === page.fetchedAt {
        revealTop()
      } else {
        revealTopRef.current = Some(page.fetchedAt)
      }
    | _ => ()
    }
  }, (refresh, isAnchored, revealTop))
  React.useEffect2(() => {
    switch lastFetchedAt {
    | Some(at) if JsValue.isTruthy(at) =>
      lastFetchRef.current = at
      if Some(at) === revealTopRef.current {
        revealTopRef.current = None
        revealTop()
      }
    | _ => ()
    }
    None
  }, (lastFetchedAt, revealTop))

  // An empty cursor-bearing query is still being topped up by auto-pagination.
  let checkForNew = FeedRootUi.useNonReactiveCallback(
    NativeControl.createSelectedAwaitFinallyGuard(() =>
      switch (topPage, onHasNew) {
      | (Some(top), Some(onHasNew))
        if !isFetching &&
        !isRefreshing &&
        !isAnchored &&
        !(isEmpty && hasNextPage) &&
        enabled === Some(true) &&
        disablePoll !== Some(true) =>
        if feedUriOrActorDid === Some(FeedRootUi.discoverFeedUri) {
          onHasNew(true)
          None
        } else {
          Some({
            start: () => PostFeed.pollLatest(Some(top), createFeedApi()),
            onSuccess: found =>
              if found === Some(true) {
                if isEmpty {
                  refreshToTop()->ignore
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
  UseNewPostsCheck.useNewPostsCheck({
    topFetchedAt: lastFetchedAt,
    isEmpty,
    isActive: isAnchored && isActive,
    isBusy: isRefreshing || (isFetching && !isFetchingNextPage),
    interval: ?pollInterval,
    check: adoptCheck(async trigger =>
      switch prepend.check(trigger) {
      | None =>
        Pending(
          nativePoll(
            PostFeed.pollLatest(
              feedData->Option.flatMap(data => data.pages->Array.get(0)),
              createFeedApi(),
            ),
          ),
        )
      | Some(staging) =>
        switch await staging {
        | Some(page)
          if PostFeed.hasUnseenPosts(
            feedData->Option.flatMap(data => data.pages->Array.get(0)),
            page.feed,
          ) =>
          onHasNew->Option.forEach(callback => callback(true))
        | _ => ()
        }
        NoResult
      }
    ),
    onFound: (_, _) =>
      if isEmpty {
        refreshToTop()->ignore
      } else {
        onHasNew->Option.forEach(callback => callback(true))
      },
  })
  let isScrolledDownRef = React.useRef(false)
  let handleScrolledDownChange = isScrolledDown => {
    isScrolledDownRef.current = isScrolledDown
    onScrolledDownChange->Option.forEach(callback => callback(isScrolledDown))
  }
  let myDid = currentAccount->Option.map(account => account.did)->Option.getOr("")
  let onPostCreated = React.useCallback5(() => {
    if (
      !isScrolledDownRef.current &&
      (feed === "following" || feed === "author|" ++ myDid ++ "|posts_and_author_threads")
    ) {
      if enabled === Some(true) {
        refreshToTop()->ignore
      } else {
        StructuredQueryKey.truncateAndInvalidate(queryClient, queryKey(feed, None))->ignore
      }
    }
  }, (queryClient, feed, myDid, enabled, refreshToTop))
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

  let isRetryingError = isRefreshing && isError && isEmpty
  let common = FeedRootUi.usePlanInput({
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
    videoGridColumns,
    isVideoFeed,
    areVideoFeedsEnabled,
    hasPressedShowLessUris,
    ageAssuranceBannerState: (ageAssuranceBannerState :> PostFeedRows.ageAssuranceBannerState),
    isCurrentFeedAtStartupSelected,
    blockedOrMutedAuthors,
    trendingIndices,
  })
  let feedItems = React.useMemo4(() =>
    FollowingV2PostFeedRows.plan({
      common,
      isAnchored,
      isRetryingError,
      refreshError: Nullable.fromOption(refreshError),
    })
  , (common, isAnchored, isRetryingError, refreshError))
  let pill = UsePrependPill.usePrependPill({
    enabled: isAnchored,
    isActive,
    staged: prepend.staged,
    rows: feedItems,
    pages: feedData->Option.map(data => data.pages),
    offsetY: listOffsetY,
    scrollToTop: () => FeedRootUi.scrollToTop(scrollElRef, headerOffset, true),
    onRead: prepend.markRead,
  })
  let onTopRowSeen = FeedRootUi.useNonReactiveCallback(row =>
    switch (prepend.staged, topPage) {
    | (Some(_), Some(top)) =>
      switch row {
      | PostFeedRows.SliceItem({slice}) if top.slices->Array.includes(slice) =>
        prepend.onPageSeen(top.fetchedAt)
      | Gap({cursor}) if cursor === Nullable.fromOption(top.cursor) =>
        prepend.onPageSeen(top.fetchedAt)
      | _ => ()
      }
    | _ => ()
    }
  )
  let scrollHandlers = UseSettleScrollHandlers.useSettleScrollHandlers(
    listRest.scrollHandlers,
    if isAnchored {
      Some({
        onBeginDrag: () => {
          settleAtTop.onBeginDrag()
          prepend.onBeginDrag()
        },
        onEndDrag: settleAtTop.onEndDrag,
        onMomentumEnd: settleAtTop.onMomentumEnd,
        onLeaveTop: settleAtTop.onLeaveTop,
        onReachTop: prepend.markRead,
      })
    } else {
      None
    },
    listOffsetY,
  )
  let onRefresh = async () => {
    setIsPTRing(true)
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
      await refreshToTop()
      onHasNew->Option.forEach(callback => callback(false))
    }
    setIsPTRing(false)
  }
  ReactState.useImperativeHandleEveryRenderRef(rawRef(props), () => {refresh: refreshToTop})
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
    refreshToTop()->ignore
    onHasNew->Option.forEach(callback => callback(false))
  }, (refreshToTop, onHasNew))
  let onPressRetryLoadMore = React.useCallback1(() => fetchNextPage()->ignore, [fetchNextPage])
  let renderContext = FeedRootUi.useRenderContext(
    {
      renderEmptyState,
      isPageFillLimited,
      feed,
      error: ?switch refreshError {
      | Some(error) => Some(JsPromise.Error(error))
      | None => error->Nullable.toOption
      },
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
    error,
    feedTab,
  )
  let renderItem = React.useCallback4(
    ({item, index}: FeedRootUi.rowInfo) =>
      FollowingV2FeedRender.renderFollowingV2(renderContext(), onFillGap, item, index),
    (renderContext, onFillGap, error, refreshError),
  )
  let leadingRowCount = feedItems->Array.findIndex(row =>
    switch row {
    | PostFeedRows.SliceItem(_)
    | SliceViewFullThread(_)
    | ShowLessFollowup(_)
    | VideoGridRow(_)
    | FallbackMarker(_)
    | Gap(_) => true
    | _ => false
    }
  )
  let leadingRowCount = if leadingRowCount < 0 {
    feedItems->Array.length
  } else {
    leadingRowCount
  }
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
  let onItemSeen = React.useCallback6(item => {
    feedFeedback.onItemSeen(item)
    onTopRowSeen(item)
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
  }, (feedFeedback, onTopRowSeen, feed, liveNowConfig, getPostPosition, analytics))
  <NativeView ?testID ?style>
    <ScrollContext
      onBeginDrag=?scrollHandlers.onBeginDrag
      onEndDrag=?scrollHandlers.onEndDrag
      onScroll=?scrollHandlers.onScroll
      onMomentumEnd=?scrollHandlers.onMomentumEnd
    >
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
        maintainVisibleContentPosition=?{if isAnchored {
          Some({minIndexForVisible: Int.toFloat(leadingRowCount)})
        } else {
          None
        }}
        onLayout=?{if isAnchored {
          Some(listRest.onLayout)
        } else {
          None
        }}
      />
    </ScrollContext>
    {if isAnchored {
      <PrependPill
        visible=pill.visible
        count={Int.toFloat(pill.count)}
        authors=pill.authors
        onPress=pill.onPress
      />
    } else {
      ReactElements.falseNode
    }}
  </NativeView>
}

let make = React.memo(component)
let \"PostFeed" = make
