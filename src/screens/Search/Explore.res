type props = {focusSearchInput: option<SearchQueryManager.tab> => unit, headerHeight: float}

let keyExtractor = (row: ExploreSections.item, _) => ExploreSections.key(row)
let viewabilityConfig: AppList.viewabilityConfig = {itemVisiblePercentThreshold: 100}
let popularInterests = Interests.popularInterests->Array.map(interest => (interest :> string))

@react.componentWithProps
let make = ({focusSearchInput}: props) => {
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let preferencesQuery = PreferenceQueries.usePreferencesQuery()
  let preferences = ReactQuery.fullData(preferencesQuery)
  let preferencesError = Nullable.make(ReactQuery.fullRawReason(preferencesQuery))
  let moderation = ModerationOptions.useModerationOpts()
  let (selectedInterest, selectInterest) = ReactState.useNullStringState(Null.null)

  let {contentLanguages} = LanguagePreferences.useLanguagePrefs()
  let useFullExperience = React.useMemo1(
    () =>
      contentLanguages->Array.length == 0 ||
        LanguageMatch.basicFilterMany("en", contentLanguages)->Array.length > 0,
    [contentLanguages],
  )
  let personalizedInterests = preferences->Option.map(prefs => prefs.interests.tags)
  let interests = Interests.useInterestsDisplayNames()
  let rankedInterests = interests->Dict.keysToArray
  rankedInterests->Array.sort(InterestTabs.boostInterests(Nullable.make(popularInterests)))
  rankedInterests->Array.sort(
    InterestTabs.boostInterests(Nullable.fromOption(personalizedInterests)),
  )
  let category = switch selectedInterest {
  | Null.Value(value) if value != "" => Some(Null.make(value))
  | _ if useFullExperience => Some(Null.null)
  | _ => rankedInterests->Array.get(0)->Option.map(Null.make)
  }
  let suggestedUsersQuery = UseGetSuggestedUsersForExploreQuery.useGetSuggestedUsersForExploreQuery(
    Some({category: ?category}),
  )
  let suggestedUsers = ReactQuery.fullData(suggestedUsersQuery)
  let suggestedUsersIsLoading = ReactQuery.fullLoadingObserved(suggestedUsersQuery)
  let suggestedUsersError = Nullable.make(ReactQuery.fullRawReason(suggestedUsersQuery))
  let suggestedUsersIsRefetching = ReactQuery.fullRefetchingObserved(suggestedUsersQuery)

  let feedsQuery = FeedQueries.useGetPopularFeedsQuery(
    Nullable.make({FeedQueries.limit: 10., enabled: useFullExperience}),
  )
  let {
    data: feeds,
    hasNextPage: hasNextFeedsPage,
    isLoading: isLoadingFeeds,
    isFetchingNextPage: isFetchingNextFeedsPage,
    fetchNextPage: fetchNextFeedsPage,
  } = feedsQuery
  let feeds = feeds->Nullable.toOption
  let feedsError = ReactQuery.infiniteReason(feedsQuery)
  let showInterestsNux = switch NuxQueries.useNux("ExploreInterestsCard") {
  | Resolved({nux}) => !(nux->Option.mapOr(false, nux => nux.completed))
  | _ => false
  }

  let suggestedPacksQuery = SuggestedStarterPacksQueries.useSuggestedStarterPacksQuery({
    enabled: useFullExperience,
  })
  let suggestedSPs = suggestedPacksQuery.data->Nullable.toOption
  let isLoadingSuggestedSPs = suggestedPacksQuery.isLoading
  let suggestedSPsError = ReactQuery.observedReason(suggestedPacksQuery)
  let isRefetchingSuggestedSPs = ReactQuery.isRefetchingObserved(suggestedPacksQuery)

  let isLoadingMoreFeeds = isFetchingNextFeedsPage && !isLoadingFeeds
  let (hasPressedLoadMoreFeeds, setHasPressedLoadMoreFeeds) = ReactState.useBoolState(false)
  let loadMoreFeeds = React.useCallback6(() => {
    if isFetchingNextFeedsPage || !hasNextFeedsPage || JsValue.isTruthy(feedsError) {
      Promise.resolve()
    } else if !hasPressedLoadMoreFeeds {
      setHasPressedLoadMoreFeeds(true)
      Promise.resolve()
    } else {
      NativeControl.createAwaitGuard(
        (_: unit) => fetchNextFeedsPage(),
        () => (),
        reason =>
          PostUi.loggerErrorRaw(
            PostUi.logger(analytics),
            "Failed to load more suggested follows",
            dict{"message": JsValue.toUnknown(reason)},
          )->ignore,
      )()
    }
  }, (
    analytics,
    isFetchingNextFeedsPage,
    hasNextFeedsPage,
    feedsError,
    fetchNextFeedsPage,
    hasPressedLoadMoreFeeds,
  ))

  let suggestedFeedsQuery = UseGetSuggestedFeedsQuery.useGetSuggestedFeedsQuery({
    enabled: useFullExperience,
  })
  let suggestedFeeds = suggestedFeedsQuery.data->Nullable.toOption
  let suggestedFeedsError = ReactQuery.observedReason(suggestedFeedsQuery)
  let (feedPreviewsEnabled, setFeedPreviewsEnabled) = ReactState.useBoolState(false)
  let {data: feedPreviewSlices, query: previewQuery} = ExploreFeedPreviews.useFeedPreviews(
    suggestedFeeds->Option.mapOr([], data => data.feeds->Array.map(({feed}) => feed)),
    Some(useFullExperience && feedPreviewsEnabled),
  )
  let {
    isPending: isPendingFeedPreviews,
    isFetchingNextPage: isFetchingNextPageFeedPreviews,
    fetchNextPage: fetchNextPageFeedPreviews,
    hasNextPage: hasNextPageFeedPreviews,
  } = previewQuery
  let feedPreviewSlicesError = ReactQuery.infiniteReason(previewQuery)

  let queryClient = ReactQuery.useQueryClient()
  let (isPTR, setIsPTR) = ReactState.useBoolState(false)
  let refresh = React.useCallback2(async () => {
    setIsPTR(true)
    let _ = await Promise.all([
      ReactQuery.resetQueries(
        queryClient,
        {queryKey: UseGetTrendsQuery.createGetTrendsQueryKey(None)},
      ),
      ReactQuery.resetQueries(
        queryClient,
        {queryKey: SuggestedStarterPacksQueries.createSuggestedStarterPacksQueryKey(None)},
      ),
      ReactQuery.resetQueries(
        queryClient,
        {queryKey: [UseGetSuggestedUsersForExploreQuery.getSuggestedUsersForExploreQueryKeyRoot]},
      ),
      ReactQuery.resetQueries(queryClient, {queryKey: [ActorSearchQueries.\"RQKEY_ROOT"]}),
      ReactQuery.resetQueries(
        queryClient,
        {queryKey: UseGetSuggestedFeedsQuery.createGetSuggestedFeedsQueryKey()},
      ),
    ])
    setIsPTR(false)
  }, (queryClient, setIsPTR))

  let loadMoreFeedPreviews = React.useCallback6(() => {
    if (
      isPendingFeedPreviews ||
      isFetchingNextPageFeedPreviews ||
      !hasNextPageFeedPreviews ||
      JsValue.isTruthy(feedPreviewSlicesError)
    ) {
      Promise.resolve()
    } else {
      NativeControl.createAwaitGuard(
        (_: unit) => fetchNextPageFeedPreviews(),
        () => (),
        reason =>
          PostUi.loggerErrorRaw(
            PostUi.logger(analytics),
            "Failed to load more feed previews",
            dict{"message": JsValue.toUnknown(reason)},
          )->ignore,
      )()
    }
  }, (
    analytics,
    isPendingFeedPreviews,
    isFetchingNextPageFeedPreviews,
    hasNextPageFeedPreviews,
    feedPreviewSlicesError,
    fetchNextPageFeedPreviews,
  ))

  let topBorder = React.useMemo0(ExploreSections.topBorder)
  let trendingTopics = React.useMemo0(ExploreSections.trendingTopics)
  let suggestedFollows = ReactState.useMemo8(() =>
    ExploreSections.suggestedFollows({
      translate,
      moderationAvailable: moderation->Option.isSome,
      suggestedUsers,
      loading: suggestedUsersIsLoading || suggestedUsersIsRefetching,
      error: suggestedUsersError,
      selectedInterest,
      useFullExperience,
    })
  , (
    translate,
    moderation,
    suggestedUsers,
    suggestedUsersIsLoading,
    suggestedUsersIsRefetching,
    suggestedUsersError,
    selectedInterest,
    useFullExperience,
  ))
  let suggestedFeedsModule = ReactState.useMemo13(() =>
    ExploreSections.suggestedFeeds({
      translate,
      useFullExperience,
      suggestedFeeds,
      feeds,
      preferencesAvailable: preferences->Option.isSome,
      suggestedFeedsError,
      preferencesError,
      feedsError,
      hasNextFeedsPage,
      hasPressedLoadMoreFeeds,
      isLoadingMoreFeeds,
      onLoadMoreFeeds: loadMoreFeeds,
    })
  , (
    translate,
    analytics,
    useFullExperience,
    suggestedFeeds,
    preferences,
    suggestedFeedsError,
    preferencesError,
    feedsError,
    hasNextFeedsPage,
    hasPressedLoadMoreFeeds,
    isLoadingMoreFeeds,
    loadMoreFeeds,
    feeds,
  ))
  let suggestedPacks = React.useMemo5(() =>
    ExploreSections.suggestedPacks({
      translate,
      suggestedPacks: suggestedSPs,
      loading: isLoadingSuggestedSPs || isRefetchingSuggestedSPs,
      error: suggestedSPsError,
    })
  , (suggestedSPs, translate, isLoadingSuggestedSPs, suggestedSPsError, isRefetchingSuggestedSPs))
  let feedPreviews = React.useMemo2(
    () => ExploreSections.feedPreviews(feedPreviewSlices, isFetchingNextPageFeedPreviews),
    (feedPreviewSlices, isFetchingNextPageFeedPreviews),
  )
  let interestsNux = React.useMemo1(
    () => ExploreSections.interestsNux(showInterestsNux),
    [showInterestsNux],
  )
  let items = ReactState.useMemo8(() =>
    ExploreSections.items({
      topBorder,
      interestsNux,
      trendingTopics,
      suggestedFollows,
      suggestedFeeds: suggestedFeedsModule,
      suggestedPacks,
      feedPreviews,
      useFullExperience,
    })
  , (
    topBorder,
    suggestedFollows,
    suggestedPacks,
    suggestedFeedsModule,
    trendingTopics,
    feedPreviews,
    interestsNux,
    useFullExperience,
  ))

  let renderItem = ReactState.useCallback13(
    ({item, index}: AppList.renderInfo<ExploreSections.item>) =>
      ExploreRows.render(
        {
          analytics,
          theme,
          focusSearchInput,
          selectedInterest,
          selectInterest,
          moderation,
          interests,
          translate,
          fetchNextPage: fetchNextPageFeedPreviews,
        },
        item,
        index,
      ),
    (
      analytics,
      theme.atoms.border_contrast_low,
      theme.atoms.bg_contrast_25,
      theme.atoms.text_contrast_medium,
      theme.atoms.bg,
      theme.palette.negative_400,
      focusSearchInput,
      selectedInterest,
      moderation,
      interests,
      useFullExperience,
      translate,
      fetchNextPageFeedPreviews,
    ),
  )
  let stickyHeaderIndices = React.useMemo1(
    () => ExploreSections.stickyHeaderIndices(items),
    [items],
  )

  let reported = React.useRef(Map.make())
  let seenProfiles = React.useRef(Set.make())
  let seenFeeds = React.useRef(Set.make())
  let seenStarterPacks = React.useRef(Set.make())
  let onItemSeen = React.useCallback2((row, _) => {
    let section = switch row {
    | ExploreSections.TrendingTopics(_) => Some(ExploreMetricModule.trendingTopics)
    | TrendingVideos(_) => Some(ExploreMetricModule.trendingVideos)
    | Profile({profile, recId}) =>
      let did = ProfileModeration.did(profile)
      if !Set.has(seenProfiles.current, did) {
        seenProfiles.current->Set.add(did)
        let position = suggestedFollows->Array.findIndex(row =>
          switch row {
          | Profile({profile}) => ProfileModeration.did(profile) == did
          | _ => false
          }
        )
        PostUi.metricEvent(
          analytics,
          MetricEvent.suggestedUserSeen,
          {
            logContext: #Explore,
            ?recId,
            position: Int.toFloat(position == -1 ? 0 : position - 1),
            suggestedDid: did,
            category: Null.null,
          },
        )
      }
      Some(ExploreMetricModule.suggestedAccounts)
    | Feed({feed, ?recommendation}) =>
      recommendation->Option.forEach(suggestion => {
        let key =
          suggestion.recId->Option.getOr("legacy") ++ ":" ++ RescriptAtproto.FeedView.uri(feed)
        if !Set.has(seenFeeds.current, key) {
          seenFeeds.current->Set.add(key)
          PostUi.metricEvent(
            analytics,
            MetricEvent.feedSuggestionSeen,
            ExploreRows.feedMetric(feed, suggestion),
          )
        }
      })
      Some(ExploreMetricModule.suggestedFeeds)
    | StarterPack({view, recommendation}) =>
      let key =
        recommendation.recId->Option.getOr("legacy") ++
        ":" ++
        RescriptAtproto.StarterPackView.uri(view)
      switch recommendation.recId {
      | Some(recId) if JsValue.isTruthy(recId) && !Set.has(seenStarterPacks.current, key) =>
        seenStarterPacks.current->Set.add(key)
        PostUi.metricEvent(
          analytics,
          MetricEvent.starterPackSuggestionSeen,
          {
            logContext: #Explore,
            starterPack: RescriptAtproto.StarterPackView.uri(view),
            recId,
            position: Int.toFloat(recommendation.position),
          },
        )
      | _ => ()
      }
      Some(ExploreMetricModule.suggestedStarterPacks)
    | SliceItem({feed}) => Some(ExploreMetricModule.feed(RescriptAtproto.FeedView.uri(feed)))
    | _ => None
    }
    section->Option.forEach(name =>
      if !Map.has(reported.current, name) {
        reported.current->Map.set(name, name)
        PostUi.metricEvent(analytics, MetricEvent.exploreModuleSeen, {\"module": name})
      }
    )
  }, (analytics, suggestedFollows))

  <AppList
    data={Null.make(items)}
    renderItem={Null.make(renderItem)}
    keyExtractor
    desktopFixedHeight={ViewsTypes.Fixed(true)}
    contentContainerStyle={NativeStyle.Object(dict{"paddingBottom": JsValue.toUnknown(100)})}
    keyboardShouldPersistTaps=#handled
    keyboardDismissMode=#"on-drag"
    stickyHeaderIndices=?{if AppEnv.isNative {
      Some(stickyHeaderIndices)
    } else {
      None
    }}
    viewabilityConfig
    onItemSeen
    onEndReached={_ =>
      if useFullExperience {
        if !feedPreviewsEnabled {
          setFeedPreviewsEnabled(true)
        } else {
          loadMoreFeedPreviews()->ignore
        }
      }}
    onEndReachedThreshold=4.
    initialNumToRender=10
    windowSize=?{if AppEnv.isAndroid {
      Some(11.)
    } else {
      None
    }}
    // Larger Android/iOS batches avoid dynamic sticky-header jumps.
    maxToRenderPerBatch=?{if AppEnv.isAndroid {
      Some(10)
    } else if AppEnv.isIos {
      Some(20)
    } else {
      None
    }}
    updateCellsBatchingPeriod=50.
    refreshing=isPTR
    onRefresh={() => refresh()->ignore}
  />
}

let \"Explore" = make
