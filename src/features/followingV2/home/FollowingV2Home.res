// Keep the Following-v2 Home fork separate from legacy Home so future
// feed-navigation changes remain independently reviewable.
module Animated = Bindings.Reanimated
module Lingui = Bindings.Lingui
module Pager = HomePagerUi.Pager

type homeMode = Demo | SignedIn | SignedOut

let homeFeed = (allFeeds, index) => allFeeds->Bindings.JsArray.getNullable(index)
let feedType = feed => feed->String.split("|")->Array.getUnsafe(0)
let hotFeed = () => `feedgen|${HomePagerUi.prodDefaultFeed("whats-hot")}`

module Ready = {
  let \"HomeScreenReady" = React.component((props: dict<unknown>) => {
    let preferences = HomePagerUi.preferences(props)
    let pinnedFeedInfos = HomePagerUi.pinnedFeedInfos(props)
    let {i18n} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let allFeeds = React.useMemo1(
      () => pinnedFeedInfos->Bindings.JsArray.map(feed => feed.FeedQueries.feedDescriptor),
      [pinnedFeedInfos],
    )
    let rawSelected = SelectedFeed.useSelectedFeed()
    let rawSelected = switch Nullable.toOption(rawSelected) {
    | Some(_) => rawSelected
    | None => homeFeed(allFeeds, 0)
    }
    let setSelectedFeed = SelectedFeed.useSetSelectedFeed()
    let foundIndex = allFeeds->Bindings.JsArray.indexOfNullable(rawSelected)
    let selectedIndex = foundIndex < 0 ? 0 : foundIndex
    let maybeSelectedFeed = homeFeed(allFeeds, selectedIndex)
    let selectedFeedInfo = pinnedFeedInfos->Bindings.JsArray.getNullable(selectedIndex)
    let requestNotificationsPermission = HomePagerUi.useRequestNotificationsPermission()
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
    let (pressedIndex, setPressedIndex) = Bindings.ReactState.useEmptyIntState()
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
    let headerMode = HomePagerUi.useHomeHeaderMode()
    let withSpring = Animated.withSpringAnimatableValue
    let springDefaults = Animated.springDefaults
    let showHeader = React.useMemo1(() =>
      @directive("'worklet'") () => {
        headerMode->Animated.set(
          withSpring(
            0.,
            dict{
              ...springDefaults,
              "overshootClamping": Bindings.JsValue.toUnknown(true),
            },
          ),
        )
      }
    , [headerMode])

    Bindings.ReactNavigation.useFocusEffectCleanup(
      React.useCallback1(() => () => showHeader(), [showHeader]),
    )
    Bindings.ReactNavigation.useFocusEffect(
      HomePagerUi.useNonReactiveCallback(() => {
        switch Nullable.toOption(maybeSelectedFeed) {
        | Some(feed) if Bindings.JsValue.isTruthy(feed) =>
          ax->HomePagerUi.displayMetric({
            index: selectedIndex,
            feedType: feedType(feed),
            feedUrl: feed,
            reason: #focus,
          })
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
      | Some(feed) if Bindings.JsValue.isTruthy(feed) =>
        ax->HomePagerUi.displayMetric({index, feedType: feedType(feed), feedUrl: feed})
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
      let raw = Bindings.JsObject.omitOwnEnumerable(props, [])
      let feeds = if demoMode {
        Bindings.JsValue.toUnknown([
          {FeedNames.displayName: "Following", uri: FeedDefaultsUi.timeline.value},
          {displayName: "Discover", uri: HomePagerUi.discoverFeedUri},
        ])
      } else {
        Bindings.JsValue.toUnknown(pinnedFeedInfos)
      }
      React.jsxKeyed(
        HomeHeader.make,
        dict{
          ...raw,
          "testID": Bindings.JsValue.toUnknown("homeScreenFeedTabs"),
          "onPressSelected": Bindings.JsValue.toUnknown(onPressSelected),
          "feeds": feeds,
        },
        ~key="FEEDS_TAB_BAR",
        (),
      )
    }, (onPressSelected, pinnedFeedInfos, demoMode))

    let renderFollowingEmptyState = React.useCallback0(() => <HomePagerUi.FollowingEmpty />)
    let renderCustomFeedEmptyState = React.useCallback0(() => <HomePagerUi.CustomEmpty />)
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
          feedInfo={pinnedFeedInfos->Bindings.JsArray.getNullable(0)}
        />
        <FollowingV2HomeUi.FeedPage
          testID="customFeedPage"
          isPageFocused=true
          isPageAdjacent=false
          feed={hotFeed()}
          renderEmptyState={renderCustomFeedEmptyState}
          feedInfo={pinnedFeedInfos->Bindings.JsArray.getNullable(0)}
        />
      </HomePagerUi.DemoPager>
    | SignedIn =>
      <Pager
        key={allFeeds->Bindings.JsArray.join(",")}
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
          ->Bindings.JsArray.mapWithIndex((feedInfo, index) => {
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
                renderEndOfFeed={HomePagerUi.followingEnd}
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
          feedInfo={pinnedFeedInfos->Bindings.JsArray.getNullable(0)}
        />
      </Pager>
    }
  })

  let make = \"HomeScreenReady"
}

module Style = Bindings.NativeStyle

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"

type readiness =
  | Waiting
  | Ready(ProfileListScreenUi.preferences, array<FeedQueries.savedFeedSourceInfo>)

let readiness = (preferences, pinnedFeeds, isLoading) =>
  switch (preferences->Nullable.toOption, pinnedFeeds->Nullable.toOption) {
  | (Some(preferences), Some(feeds)) if !isLoading => Ready(preferences, feeds)
  | _ => Waiting
  }

let styles = Bindings.NativeApi.StyleSheet.create({
  "loading": Style.Object(
    dict{
      "height": Bindings.JsValue.toUnknown("100%"),
      "alignContent": Bindings.JsValue.toUnknown("center"),
      "justifyContent": Bindings.JsValue.toUnknown("center"),
      "paddingBottom": Bindings.JsValue.toUnknown(100),
    },
  ),
})

let shouldShowSplash = currentAccount =>
  if isWeb && !Bindings.JsValue.isTruthy(currentAccount) {
    switch Bindings.Url.params(Bindings.BrowserLocation.search)->Bindings.Url.get("splash") {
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
  let pinnedFeedInfos = pinnedQuery->Bindings.ReactQuery.fullDataObserved
  let isLoading = pinnedQuery->Bindings.ReactQuery.fullLoadingObserved

  React.useEffect5(() => {
    if shouldShowSplash(currentAccount) {
      setShowLoggedOut(true)
    } else {
      let params = props->HomeScreenUi.route->HomeScreenUi.params
      if (
        Bindings.JsValue.isTruthy(currentAccount) &&
        props->HomeScreenUi.route->HomeScreenUi.name == "Start"
      ) {
        switch Nullable.toOption(params) {
        | Some(params)
          if Bindings.JsValue.isTruthy(HomeScreenUi.packName(params)) &&
          Bindings.JsValue.isTruthy(HomeScreenUi.rkey(params)) =>
          props
          ->HomeScreenUi.navigation
          ->Bindings.ReactNavigation.navigateWithParams(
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
    <LayoutHeaderUi.Screen testID="HomeScreen" noInsetTop={isNative}>
      <HomeScreenUi.HeaderModeProvider>
        {React.jsx(
          Ready.make,
          dict{
            ...Bindings.JsObject.omitOwnEnumerable(props, []),
            "preferences": Bindings.JsValue.toUnknown(preferences),
            "pinnedFeedInfos": Bindings.JsValue.toUnknown(pinnedFeedInfos),
          },
        )}
      </HomeScreenUi.HeaderModeProvider>
    </LayoutHeaderUi.Screen>
  | Waiting =>
    <LayoutHeaderUi.Screen>
      <LayoutHeaderUi.Center style={styles["loading"]}>
        <Bindings.NativeControls.BareActivityIndicator size=#large />
      </LayoutHeaderUi.Center>
    </LayoutHeaderUi.Screen>
  }
})

let make = \"HomeScreen"
