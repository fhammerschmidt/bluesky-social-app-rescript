// Keep the Following-v2 Home fork separate from legacy Home so future
// feed-navigation changes remain independently reviewable.
module Animated = Reanimated
module Pager = HomePagerUi.Pager

type homeMode = Demo | SignedIn | SignedOut

let homeFeed = (allFeeds, index) => allFeeds->JsArray.getNullable(index)
let feedType = feed => feed->String.split("|")->Array.getUnsafe(0)
let hotFeed = () => `feedgen|${HomePagerUi.prodDefaultFeed("whats-hot")}`

module Ready = {
  let \"HomeScreenReady" = React.component((props: dict<unknown>) => {
    let preferences = HomePagerUi.preferences(props)
    let pinnedFeedInfos = HomePagerUi.pinnedFeedInfos(props)
    let {i18n} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let allFeeds = React.useMemo1(
      () => pinnedFeedInfos->JsArray.map(feed => feed.FeedQueries.feedDescriptor),
      [pinnedFeedInfos],
    )
    let rawSelected = SelectedFeed.useSelectedFeed()
    let rawSelected = switch Nullable.toOption(rawSelected) {
    | Some(_) => rawSelected
    | None => homeFeed(allFeeds, 0)
    }
    let setSelectedFeed = SelectedFeed.useSetSelectedFeed()
    let foundIndex = allFeeds->JsArray.indexOfNullable(rawSelected)
    let selectedIndex = foundIndex < 0 ? 0 : foundIndex
    let maybeSelectedFeed = homeFeed(allFeeds, selectedIndex)
    let selectedFeedInfo = pinnedFeedInfos->JsArray.getNullable(selectedIndex)
    let requestNotificationsPermission = Notifications.useRequestNotificationsPermission()
    let title = switch selectedFeedInfo {
    | Nullable.Value(info) =>
      Nullable.make(FeedNames.getLocalizedFeedName(info :> FeedNames.feedNameSource, i18n))
    | Nullable.Null => Nullable.null
    | Nullable.Undefined => Nullable.undefined
    }
    HomePagerUi.useSetTitle(title)
    HomePagerUi.useOTAUpdates()
    React.useEffect1(() => {
      requestNotificationsPermission(#Home)->ignore
      None
    }, [requestNotificationsPermission])

    let pagerRef = React.useRef(Nullable.null)
    // Mount and prefetch the pressed adjacent page until its scroll settles.
    let (pressedIndex, setPressedIndex) = ReactState.useEmptyIntState()
    let lastPagerReportedIndex = React.useRef(selectedIndex)
    React.useLayoutEffect1(() => {
      if selectedIndex != lastPagerReportedIndex.current {
        lastPagerReportedIndex.current = selectedIndex
        switch pagerRef.current->Nullable.toOption {
        | Some(pager) => HomePagerUi.setPage(pager, selectedIndex)
        | None => ()
        }
      }
      None
    }, [selectedIndex])

    let {hasSession} = BadgeUi.useSession()
    let headerMode = MainScrollProvider.useHomeHeaderMode()
    let withSpring = Animated.withSpringAnimatableValue
    let springDefaults = Animated.springDefaults
    let showHeader = React.useMemo1(() =>
      @directive("'worklet'") () => {
        headerMode->Animated.set(
          withSpring(
            0.,
            dict{
              ...springDefaults,
              "overshootClamping": JsValue.toUnknown(true),
            },
          ),
        )
      }
    , [headerMode])

    ReactNavigation.useFocusEffectCleanup(
      React.useCallback1(() => () => showHeader(), [showHeader]),
    )
    ReactNavigation.useFocusEffect(
      HomePagerUi.useNonReactiveCallback(() => {
        switch Nullable.toOption(maybeSelectedFeed) {
        | Some(feed) if JsValue.isTruthy(feed) =>
          ax->PostUi.metricEvent(
            MetricEvent.homeFeedDisplayed,
            {
              index: Int.toFloat(selectedIndex),
              feedType: feedType(feed),
              feedUrl: feed,
              reason: "focus",
            },
          )
        | _ => ()
        }
      }),
    )

    let onPageSelected = React.useCallback4(index => {
      showHeader()
      let maybeFeed = homeFeed(allFeeds, index)

      // Set the reported index before changing selection so Android cannot loop.
      lastPagerReportedIndex.current = index
      setSelectedFeed(maybeFeed)
      setPressedIndex(None)
      switch Nullable.toOption(maybeFeed) {
      | Some(feed) if JsValue.isTruthy(feed) =>
        ax->PostUi.metricEvent(
          MetricEvent.homeFeedDisplayed,
          {index: Int.toFloat(index), feedType: feedType(feed), feedUrl: feed},
        )
      | _ => ()
      }
    }, (ax, setSelectedFeed, showHeader, allFeeds))
    let onPressSelected = React.useCallback0(() => HomePagerUi.emitSoftReset())
    let onPageScrollStateChanged = React.useMemo1(() =>
      @directive("'worklet'") state => {
        if state == #dragging {
          showHeader()
        }
      }
    , [showHeader])

    let (demoMode, _) = HomePagerUi.useDemoMode()
    let renderTabBar = React.useCallback3((props: HomePagerUi.tabBarProps) => {
      let raw = JsObject.omitOwnEnumerable(props, [])
      let feeds = if demoMode {
        JsValue.toUnknown([
          {FeedNames.displayName: "Following", uri: FeedDefaultsUi.timeline.value},
          {displayName: "Discover", uri: HomePagerUi.discoverFeedUri},
        ])
      } else {
        JsValue.toUnknown(pinnedFeedInfos)
      }
      React.jsxKeyed(
        HomeHeader.make,
        dict{
          ...raw,
          "testID": JsValue.toUnknown("homeScreenFeedTabs"),
          "onPressSelected": JsValue.toUnknown(onPressSelected),
          "feeds": feeds,
        },
        ~key="FEEDS_TAB_BAR",
        (),
      )
    }, (onPressSelected, pinnedFeedInfos, demoMode))

    let renderFollowingEmptyState = React.useCallback0(() => <FollowingEmptyState />)
    let renderCustomFeedEmptyState = React.useCallback0(() => <CustomFeedEmptyState />)
    let mode = demoMode ? Demo : hasSession ? SignedIn : SignedOut
    switch mode {
    | Demo =>
      <HomePagerUi.DemoPager
        ref={pagerRef} testID="homeScreen" onPageSelected renderTabBar initialPage={selectedIndex}
      >
        <FollowingV2HomeUi.FeedPage
          testID="demoFeedPage"
          isPageFocused=true
          isPageAdjacent=false
          feed="demo"
          renderEmptyState={renderCustomFeedEmptyState}
          feedInfo={pinnedFeedInfos->JsArray.getNullable(0)}
        />
        <FollowingV2HomeUi.FeedPage
          testID="customFeedPage"
          isPageFocused=true
          isPageAdjacent=false
          feed={hotFeed()}
          renderEmptyState={renderCustomFeedEmptyState}
          feedInfo={pinnedFeedInfos->JsArray.getNullable(0)}
        />
      </HomePagerUi.DemoPager>
    | SignedIn =>
      <Pager
        key={allFeeds->JsArray.join(",")}
        ref={pagerRef}
        testID="homeScreen"
        initialPage={selectedIndex}
        onPageSelected
        onTabPressed={setPressedIndex}
        onPageScrollStateChanged
        renderTabBar
      >
        {if Array.length(pinnedFeedInfos) > 0 {
          pinnedFeedInfos
          ->JsArray.mapWithIndex((feedInfo, index) => {
            let feed = feedInfo.feedDescriptor
            let isPageFocused = maybeSelectedFeed === Nullable.make(feed)
            let isPageAdjacent =
              Math.abs(Int.toFloat(selectedIndex) - Int.toFloat(index)) == 1. ||
                pressedIndex === Some(index)
            if feed == "following" {
              <FollowingV2HomeUi.FollowingPage
                key=feed
                testID="followingFeedPage"
                isPageFocused
                isPageAdjacent
                feed
                renderEmptyState={renderFollowingEmptyState}
                renderEndOfFeed={FollowingEndOfFeed.render}
                feedInfo={Nullable.make(feedInfo)}
              />
            } else {
              let savedFeedConfig = feedInfo.savedFeed
              <FollowingV2HomeUi.CustomPage
                key=feed
                testID="customFeedPage"
                isPageFocused
                isPageAdjacent
                feed
                renderEmptyState={renderCustomFeedEmptyState}
                savedFeedConfig
                feedInfo={Nullable.make(feedInfo)}
              />
            }
          })
          ->React.array
        } else {
          <NoFeedsPinned preferences />
        }}
      </Pager>
    | SignedOut =>
      <Pager testID="homeScreen" onPageSelected onPageScrollStateChanged renderTabBar>
        <FollowingV2HomeUi.FeedPage
          testID="customFeedPage"
          isPageFocused=true
          isPageAdjacent=false
          feed={hotFeed()}
          renderEmptyState={renderCustomFeedEmptyState}
          feedInfo={pinnedFeedInfos->JsArray.getNullable(0)}
        />
      </Pager>
    }
  })

  let make = \"HomeScreenReady"
}

module Style = NativeStyle

@module("#/env") external isWeb: bool = "IS_WEB"

type readiness =
  | Waiting
  | Ready(ProfileListScreenUi.preferences, array<FeedQueries.savedFeedSourceInfo>)

let readiness = (preferences, pinnedFeeds, isLoading) =>
  switch (preferences->Nullable.toOption, pinnedFeeds->Nullable.toOption) {
  | (Some(preferences), Some(feeds)) if !isLoading => Ready(preferences, feeds)
  | _ => Waiting
  }

let styles = NativeApi.StyleSheet.create({
  "loading": Style.Object(
    dict{
      "height": JsValue.toUnknown("100%"),
      "alignContent": JsValue.toUnknown("center"),
      "justifyContent": JsValue.toUnknown("center"),
      "paddingBottom": JsValue.toUnknown(100),
    },
  ),
})

let shouldShowSplash = currentAccount =>
  if isWeb && !JsValue.isTruthy(currentAccount) {
    switch Url.params(BrowserLocation.search)->Url.get("splash") {
    | Null.Value("true") => true
    | _ => false
    }
  } else {
    false
  }

let \"HomeScreen" = React.component((props: HomeScreenUi.props) => {
  let {setShowLoggedOut} = HomeScreenUi.useLoggedOutViewControls()
  let preferences = ProfileListScreenUi.usePreferencesQuery()->HomeScreenUi.preferencesData
  let currentAccount = BadgeUi.useSession()->HomeScreenUi.currentAccount
  let pinnedQuery = FeedQueries.usePinnedFeedsInfos()
  let pinnedFeedInfos = pinnedQuery->ReactQuery.fullDataObserved
  let isLoading = pinnedQuery->ReactQuery.fullLoadingObserved

  React.useEffect5(() => {
    if shouldShowSplash(currentAccount) {
      setShowLoggedOut(true)
    } else {
      let params = props->HomeScreenUi.route->HomeScreenUi.params
      if (
        JsValue.isTruthy(currentAccount) && props->HomeScreenUi.route->HomeScreenUi.name == "Start"
      ) {
        switch Nullable.toOption(params) {
        | Some(params)
          if JsValue.isTruthy(HomeScreenUi.packName(params)) &&
          JsValue.isTruthy(HomeScreenUi.rkey(params)) =>
          props
          ->HomeScreenUi.navigation
          ->ReactNavigation.navigateWithParams(
            "StarterPack",
            {
              "rkey": HomeScreenUi.rkey(params),
              "name": HomeScreenUi.packName(params),
            },
          )
        | _ => ()
        }
      }
    }
    None
  }, (
    currentAccount,
    props->HomeScreenUi.navigation,
    props->HomeScreenUi.route->HomeScreenUi.name,
    props->HomeScreenUi.route->HomeScreenUi.params,
    setShowLoggedOut,
  ))

  switch readiness(preferences, pinnedFeedInfos, isLoading) {
  | Ready(preferences, pinnedFeedInfos) =>
    <LayoutHeaderUi.Screen testID="HomeScreen" noInsetTop={AppEnv.isNative}>
      <MainScrollProvider.HeaderModeProvider>
        {React.jsx(
          Ready.make,
          dict{
            ...Bindings.JsObject.omitOwnEnumerable(props, []),
            "preferences": JsValue.toUnknown(preferences),
            "pinnedFeedInfos": JsValue.toUnknown(pinnedFeedInfos),
          },
        )}
      </MainScrollProvider.HeaderModeProvider>
    </LayoutHeaderUi.Screen>
  | Waiting =>
    <LayoutHeaderUi.Screen>
      <LayoutHeaderUi.Center style={styles["loading"]}>
        <NativeControls.BareActivityIndicator size=#large />
      </LayoutHeaderUi.Center>
    </LayoutHeaderUi.Screen>
  }
})

let make = \"HomeScreen"
