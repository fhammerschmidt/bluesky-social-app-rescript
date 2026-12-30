let \"FeedPageInner" = React.component((props: FeedPageUi.rawProps) => {
  let testID = FeedPageUi.testID(props)
  let isPageFocused = FeedPageUi.isPageFocused(props)
  let isPageAdjacent = FeedPageUi.isPageAdjacent(props)
  let feed = FeedPageUi.feed(props)
  let feedParams = FollowingV2FeedPageUi.feedParams(props)
  let renderEmptyState = FeedPageUi.renderEmptyState(props)
  let renderEndOfFeed = FeedPageUi.renderEndOfFeed(props)
  let savedFeedConfig = FeedPageUi.savedFeedConfig(props)
  let feedInfo = FeedPageUi.feedInfo(props)
  let ax = PostUi.useAnalytics()
  let {hasSession} = BadgeUi.useSession()
  let {translate} = Lingui.useLingui()
  let navigation = ReactNavigation.useNavigation()
  let isScreenFocused = ReactNavigation.useIsFocused()
  let openComposer = UseOpenComposer.useOpenComposer().openComposer
  let (isScrolledDown, setIsScrolledDown) = ReactState.useBoolState(false)
  let headerOffset = FeedDefaultsUi.useHeaderOffset()
  let feedFeedback = CustomFeedUi.useFeedFeedback(feedInfo, hasSession, #feed)
  let scrollElRef: ProfileSectionUi.listRef = React.useRef(Nullable.null)
  let feedRef: React.ref<Nullable.t<FollowingV2FeedPageUi.postFeedRef>> = React.useRef(
    Nullable.null,
  )
  let (hasNew, setHasNew) = ReactState.useBoolState(false)
  let setHomeBadge = HomeBadge.useSetHomeBadge()
  let isVideoFeed = React.useMemo1(() => {
    let isBskyVideoFeed = CustomFeedUi.videoFeedUris->Array.includes(FeedSourceInfo.uri(feedInfo))
    let feedIsVideoMode =
      CustomFeedUi.contentMode(feedInfo) === Nullable.make(CustomFeedUi.contentModeVideo)
    AppEnv.isNative && (isBskyVideoFeed || feedIsVideoMode)
  }, [feedInfo])
  let theme = RescriptUi.useTheme()
  let {gtMobile} = RescriptUi.useBreakpoints()

  React.useEffect3(() => {
    if isPageFocused {
      setHomeBadge(hasNew)
    }
    None
  }, (isPageFocused, hasNew, setHomeBadge))

  let scrollToTop = React.useCallback1(
    () => FeedPageUi.scrollToTop(scrollElRef, headerOffset),
    [headerOffset],
  )
  let onSoftReset = React.useCallback5(() => {
    if FeedPageUi.isAtHomeRoot(navigation) && isPageFocused {
      scrollToTop()
      switch feedRef.current {
      | Nullable.Value(ref) => FollowingV2FeedPageUi.refresh(ref)->ignore
      | _ => ()
      }
      setHasNew(false)
      ax->PostUi.metricEvent(
        MetricEvent.feedRefresh,
        {
          feedType: FeedPageUi.feedType(feed),
          feedUrl: feed,
          reason: #"soft-reset",
        },
      )
    }
  }, (ax, navigation, isPageFocused, scrollToTop, feed))

  React.useEffect2(
    () => isPageFocused ? Some(SearchShellUi.listenSoftReset(onSoftReset)) : None,
    (onSoftReset, isPageFocused),
  )

  let onPressCompose = React.useCallback1(
    () => openComposer({logContext: #Fab})->ignore,
    [openComposer],
  )
  let onPressLoadLatest = React.useCallback3(() => {
    scrollToTop()
    switch feedRef.current {
    | Nullable.Value(ref) => FollowingV2FeedPageUi.refresh(ref)->ignore
    | _ => ()
    }
    setHasNew(false)
    ax->PostUi.metricEvent(
      MetricEvent.feedRefresh,
      {
        feedType: FeedPageUi.feedType(feed),
        feedUrl: feed,
        reason: #"load-latest",
      },
    )
  }, (ax, scrollToTop, feed))

  let shouldPrefetch = AppEnv.isNative && isPageAdjacent
  let isDiscoverFeed = FeedSourceInfo.uri(feedInfo) == FeedPageUi.discoverFeedUri
  <NativeView.DataView testID dataSet={dict{"nosnippet": isDiscoverFeed ? Some("") : None}}>
    <MainScrollProvider>
      <CustomFeedUi.FeedbackProvider value=feedFeedback>
        <FollowingV2FeedPageUi.PostFeed
          testID={FeedPageUi.postTestID(testID)}
          enabled={isPageFocused || shouldPrefetch}
          isActive={isPageFocused && isScreenFocused}
          feed
          feedParams
          pollInterval=60000.
          disablePoll={hasNew || !isPageFocused}
          scrollElRef
          onScrolledDownChange={setIsScrolledDown}
          onHasNew={setHasNew}
          renderEmptyState
          renderEndOfFeed
          headerOffset
          savedFeedConfig
          isVideoFeed
          ref={feedRef}
        />
      </CustomFeedUi.FeedbackProvider>
    </MainScrollProvider>
    {(isScrolledDown || hasNew) &&
    !Eligibility.isFollowingV2Eligible(ax) &&
    !(Eligibility.isFollowingV2HomeDotEnabled(ax) && !gtMobile)
      ? <LoadLatestBtn
          onPress=onPressLoadLatest
          label={translate(Lingui.msgTag`Load new posts`)}
          showIndicator=hasNew
        />
      : ReactElements.falseNode}
    {hasSession
      ? <FAB
          testID="composeFAB"
          onPress={_ => onPressCompose()}
          icon={React.jsx(
            SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded",
            dict{
              "size": JsValue.toUnknown("lg"),
              "fill": JsValue.toUnknown(RescriptUi.white(theme.palette)),
            },
          )}
          accessibilityRole="button"
          accessibilityLabel={translate(Lingui.msg({message: "New post", context: "action"}))}
          accessibilityHint=""
        />
      : ReactElements.falseNode}
  </NativeView.DataView>
})

/** Once mounted, the page stays mounted so scroll position and data survive. */
let \"FeedPage" = React.component((props: FeedPageUi.rawProps) => {
  let isNear = FeedPageUi.isPageFocused(props) || FeedPageUi.isPageAdjacent(props)
  let (phase, setPhase) = ReactState.useVariantState(isNear ? #Mounted : #Cold)
  if isNear && phase == #Cold {
    setPhase(#Mounted)
  }
  switch phase {
  | #Cold if !isNear => <NativeView.TestPlaceholder testID={FeedPageUi.testID(props)} />
  | _ => React.jsx(\"FeedPageInner", JsObject.omitOwnEnumerable(props, []))
  }
})

let make = \"FeedPage"
