module Types = ActivityRowTypes
module Query = ReactQuery.SelectedInfinite
module Style = NativeStyle

module List = {
  type props = {
    ref: ProfileSectionUi.listRef,
    testID: string,
    data: array<Types.feedRow>,
    keyExtractor: Types.feedRow => string,
    renderItem: {item: Types.feedRow, index: int} => React.element,
    onItemSeen: (Types.feedRow, option<int>) => unit,
    onScrolledDownChange: bool => unit,
    refreshing: bool,
    onRefresh: unit => unit,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    @as("ListHeaderComponent") header: React.element,
    @as("ListEmptyComponent") empty: React.element,
    @as("ListFooterComponent") footer: React.element,
    sideBorders: bool,
    windowSize: float,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

module LoadLatestBtn = {
  type props = {onPress: unit => unit, label: string, showIndicator: bool}

  @module("#/view/com/util/load-latest/LoadLatestBtn")
  external make: React.component<props> = "LoadLatestBtn"
}

let getRecommendedMetricContext = ({Types.content: content, ?feedContext}, eyebrow, position) =>
  AtmosphereContentMetric.getContentMetric(
    content,
    {
      position,
      recommendationPlacement: eyebrow ? #mixed : #tail,
      recommendationSource: ?AtmosphereContentMetric.recommendationSource(feedContext),
    },
  )

module RecommendedRow = {
  @react.component
  let make = (~item: Types.recommendedItem, ~eyebrow, ~position, ~feedback) => {
    let {content, moderation, ?feedContext} = item
    <NativeView
      testID="activityFeedRecommendedRow"
      style={Style.Array([
        RescriptUi.pxLg,
        RescriptUi.pyMd,
        Style.Object(dict{"gap": JsValue.toUnknown(AtmosphereActivityConstants.headerGap)}),
      ])}
    >
      {eyebrow
        ? <RecommendedEyebrow contentType={AtmosphereRecordIdentity.kind(content)} ?feedContext />
        : ReactElements.falseNode}
      <ActivityContentHider moderation>
        <AtmosphereMetricsContext.ContentItem
          item={getRecommendedMetricContext(item, eyebrow, position)}
        >
          <AtmosphereFeedback.Provider value=feedback>
            <ActivityContentCard content enableAuthorBylineFallback=true />
          </AtmosphereFeedback.Provider>
        </AtmosphereMetricsContext.ContentItem>
      </ActivityContentHider>
    </NativeView>
  }
}

module RecommendedHeader = {
  @react.component
  let make = (~caughtUp, ~divider) => {
    let {translate} = Lingui.useLingui()
    <SectionHeader
      testID="activityFeedRecommendedHeader"
      title={translate(Lingui.msgTag`Recommended for you`)}
      subtitle=?{caughtUp ? Some(translate(Lingui.msgTag`You’re all caught up`)) : None}
      description={translate(
        Lingui.msg({
          message: "This feed is built from who you follow. Follow more to see their content here.",
          comment: "Under the “Recommended for you” heading in the Activity feed, which follows the viewer’s activity.",
        }),
      )}
      divider
    />
  }
}

module FeedItem = {
  @react.component
  let make = (
    ~row,
    ~position,
    ~previous: option<Types.feedRow>,
    ~feedback,
    ~onPressSeeMoreApps=?,
  ) =>
    switch row {
    | Types.Activity({row}) => <ActivityRow row position divider=false />
    | Recommended({item, eyebrow}) => <RecommendedRow item eyebrow position feedback />
    | RecommendedHeader({caughtUp}) =>
      <RecommendedHeader caughtUp divider={Option.isSome(previous)} />
    | Interstitial({interstitial: {kind: #featuredApps}}) =>
      <FeaturedAppsInterstitial onPressSeeMore=?onPressSeeMoreApps />
    | Interstitial({interstitial: {kind: #recommendedPublications}}) =>
      <RecommendedPublicationsInterstitial />
    }
}

module EmptyState = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    <NativeView
      testID="activityFeedEmpty"
      style={Style.Array([RescriptUi.alignCenter, RescriptUi.pxXl, RescriptUi.py5xl])}
    >
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.textCenter,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.trans(Lingui.msg({message: "Nothing here yet. Check back soon."}))}
      </RescriptUi.Text>
    </NativeView>
  }
}

let rowKey = row =>
  switch row {
  | Types.Activity({key})
  | Recommended({key})
  | RecommendedHeader({key})
  | Interstitial({key}) => key
  }

@react.component
let make = (~ref=?, ~onPressSeeMoreApps=?) => {
  let {translate} = Lingui.useLingui()
  let queryClient = ReactQuery.useQueryClient()
  let listRef: ProfileSectionUi.listRef = React.useRef(Nullable.null)
  let (isScrolledDown, setIsScrolledDown) = ReactState.useBoolState(false)
  let query = UseActivityFeedQuery.useActivityFeedQuery()
  let data = Query.selectedInfiniteData(query)
  let error = Query.selectedError(query)
  let isError = Query.selectedIsError(query)
  let refetch = Query.selectedRefetch(query)
  let fetchNextPage = Query.selectedFetchNextPage(query)
  let retryNextPage = Query.selectedFetchNextPageUnknown(query)
  let hasNextPage = Query.selectedHasNextPage(query)
  let isFetchingNextPage = Query.selectedIsFetchingNextPage(query)
  let (refreshing, setRefreshing) = ReactState.useBoolState(false)
  let rows = data->Option.mapOr([], data => Array.flat(data.UseActivityFeedQuery.pages))
  let feedback = UseRecommendationFeedback.useRecommendationFeedback(
    data->Option.flatMap(data => data.recommendations),
  )
  let logImpression = AtmosphereMetricsContext.useLogContentImpression(rows, (row, position) =>
    switch row {
    | Types.Activity({row: Types.Card(_) as row}) =>
      AtmosphereMetricsContext.Many(AtmosphereActivityMetrics.getActivityImpressions(row, position))
    | Recommended({item, eyebrow}) if !ProfileModeration.blur(item.moderation) =>
      switch getRecommendedMetricContext(item, eyebrow, position) {
      | Some(metric) => One(metric)
      | None => NoItem
      }
    | _ => NoItem
    }
  )
  let logInterstitialSeen = AtmosphereMetricsContext.useLogInterstitialSeen(rows, (
    row,
    _position,
  ) =>
    switch row {
    | Types.Interstitial({key, interstitial: {kind}}) =>
      Some(({key, interstitial: kind}: AtmosphereMetricsContext.slot))
    | _ => None
    }
  )
  let onItemSeen = FeedRootUi.useNonReactiveCallback((row, position) => {
    logImpression(row, position)
    logInterstitialSeen(row, position)
    switch row {
    | Types.Recommended({item, recommendationPosition}) =>
      feedback.onItemSeen(item, Some(recommendationPosition))
    | _ => ()
    }
  })
  let metrics = UseLoadMetrics.useLoadMetrics({
    hasData: Option.isSome(data),
    isError,
    itemCount: Array.length(rows),
    pages: ?(data->Option.map(data => data.pages)),
  })
  let onRefresh = NativeControl.createAwaitFinallyGuard(
    () => {
      metrics.logRefresh()
      setRefreshing(true)
    },
    refetch,
    reason => JsExn.throw(reason),
    () => setRefreshing(false),
  )
  let scrollToTopAndRefresh = () => {
    listRef.current
    ->Nullable.toOption
    ->Option.forEach(list =>
      AddMembersFlowUi.scrollToOffset(list, {offset: 0.0, animated: AppEnv.isNative})
    )
    metrics.logRefresh()
    StructuredQueryKey.truncateAndInvalidate(
      queryClient,
      ReactQuery.prefixKey([UseActivityFeedQuery.useActivityFeedQueryRoot]),
    )->ignore
  }
  ReactState.useImperativeHandleEveryRenderRef(
    ref->Option.getOr(ReactRef.Undefined),
    (): AtmosphereAppsTab.handle => {scrollToTopAndRefresh: scrollToTopAndRefresh},
  )
  let onEndReached = async () => {
    if !isFetchingNextPage && hasNextPage && !isError {
      let _ = await fetchNextPage()
    }
  }
  switch data {
  | None if isError =>
    <ErrorMessage
      message={translate(Lingui.msgTag`Could not load activity. Please try again.`)}
      onPressTryAgain={() => refetch()->ignore}
    />
  | None =>
    <NativeView
      testID="activityFeedLoading"
      style={Style.Array([RescriptUi.alignCenter, RescriptUi.justifyCenter, RescriptUi.py5xl])}
    >
      <AddMembersFlowUi.Loader size=#xl />
    </NativeView>
  | Some(data) =>
    <>
      <List
        ref=listRef
        testID="activityFeedList"
        data=rows
        keyExtractor=rowKey
        renderItem={({item, index}) =>
          <FeedItem
            row=item
            position=index
            previous={rows[index - 1]}
            ?onPressSeeMoreApps
            feedback={switch item {
            | Types.Recommended({item}) => feedback.forItem(item)
            | _ => None
            }}
          />}
        onItemSeen
        onScrolledDownChange=setIsScrolledDown
        refreshing
        onRefresh={() => onRefresh()->ignore}
        onEndReached={() => onEndReached()->ignore}
        onEndReachedThreshold=4.0
        header={<>
          {rows->Array.some(row =>
            switch row {
            | Types.Activity(_) => true
            | _ => false
            }
          )
            ? <FeedHint />
            : ReactElements.falseNode}
          <LiveNowRow livestreams=data.livestreams />
        </>}
        empty={<EmptyState />}
        footer={<Lists.Footer
          isFetchingNextPage
          hasNextPage
          error=?{isError
            ? Some(Nullable.make(ModerationInboxScreenUi.cleanError(JsValue.toUnknown(error))))
            : None}
          onRetry={() => retryNextPage()}
        />}
        sideBorders=false
        windowSize=9.0
      />
      {isScrolledDown
        ? <LoadLatestBtn
            onPress=scrollToTopAndRefresh
            label={translate(Lingui.msgTag`Scroll to top and refresh`)}
            showIndicator=false
          />
        : ReactElements.falseNode}
    </>
  }
}
