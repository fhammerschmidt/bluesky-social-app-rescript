module Query = ReactQuery.SelectedInfinite
module Items = UseActivityListQuery
module Style = NativeStyle

module List = {
  type props = {
    testID: string,
    data: array<Items.item>,
    keyExtractor: (Items.item, int) => string,
    renderItem: {item: Items.item, index: int} => React.element,
    onItemSeen: (Items.item, option<int>) => unit,
    refreshing: bool,
    onRefresh: unit => unit,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    @as("ListFooterComponent") footer: React.element,
    sideBorders: bool,
    windowSize: float,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

module Warning = {
  type props = {}

  @module("#/screens/Atmosphere/ActivityTab/components/ActivityRow")
  external make: React.component<props> = "ActivityWarning"
}

let keyExtractor = (item: Items.item, index) => item.uri ++ ":" ++ Int.toString(index)

module Item = {
  @react.component
  let make = (~item: Items.item, ~position) =>
    <NativeView
      style={Style.Array([
        RescriptUi.pxLg,
        RescriptUi.pySm,
        position === 0 ? RescriptUi.ptLg : Style.False,
      ])}
    >
      {switch (item.content, item.moderation) {
      | (Some(content), Some(moderation)) =>
        <ActivityContentHider moderation>
          <AtmosphereMetricsContext.ContentItem
            item={AtmosphereContentMetric.getContentMetric(content, {position: position})}
          >
            <ActivityContentCard content />
          </AtmosphereMetricsContext.ContentItem>
        </ActivityContentHider>
      | _ => <Warning />
      }}
    </NativeView>
}

module Content = {
  @react.component
  let make = (~uris) => {
    let {translate} = Lingui.useLingui()
    let query = Items.useActivityListQuery(uris)
    let data = Query.selectedInfiniteData(query)
    let error = Query.selectedError(query)
    let isError = Query.selectedIsError(query)
    let refetch = Query.selectedRefetch(query)
    let fetchNextPage = Query.selectedFetchNextPage(query)
    let retry = Query.selectedFetchNextPageUnknown(query)
    let hasNextPage = Query.selectedHasNextPage(query)
    let isFetchingNextPage = Query.selectedIsFetchingNextPage(query)
    let (refreshing, setRefreshing) = ReactState.useBoolState(false)
    let items = data->Option.mapOr([], data => Array.flat(data.Items.pages))
    let onItemSeen = AtmosphereMetricsContext.useLogContentImpression(items, (
      item: Items.item,
      position,
    ) =>
      switch (item.content, item.moderation) {
      | (Some(content), Some(moderation)) if !ProfileModeration.blur(moderation) =>
        switch AtmosphereContentMetric.getContentMetric(content, {position: position}) {
        | Some(item) => AtmosphereMetricsContext.One(item)
        | None => NoItem
        }
      | _ => NoItem
      }
    )
    let metrics = UseLoadMetrics.useLoadMetrics({
      hasData: Option.isSome(data),
      isError,
      itemCount: Array.length(items),
      pages: ?(data->Option.map(data => data.Items.pages)),
    })
    let onRefresh = async () => {
      metrics.logRefresh()
      setRefreshing(true)
      let _ = await refetch()
      setRefreshing(false)
    }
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
        style={Style.Array([RescriptUi.alignCenter, RescriptUi.justifyCenter, RescriptUi.py5xl])}
      >
        <AddMembersFlowUi.Loader size=#xl />
      </NativeView>
    | Some(_) =>
      <List
        testID="atmosphereActivityList"
        data=items
        keyExtractor
        renderItem={({item, index}) => <Item item position=index />}
        onItemSeen
        refreshing
        onRefresh={() => onRefresh()->ignore}
        onEndReached={() => onEndReached()->ignore}
        onEndReachedThreshold=4.0
        footer={<Lists.Footer
          style={RescriptUi.borderT0}
          isFetchingNextPage
          hasNextPage
          error=?{isError
            ? Some(Nullable.make(ModerationInboxScreenUi.cleanError(JsValue.toUnknown(error))))
            : None}
          onRetry={() => retry()}
        />}
        sideBorders=false
        windowSize=9.0
      />
    }
  }
}

module ActivityList = {
  @react.component
  let make = (~uris) => {
    let isFocused = ReactNavigation.useIsFocused()
    let appState = AppState.useAppState()
    <AtmosphereMetricsContext.Scope
      surface=#activityList isActive={isFocused && appState !== Nullable.make(#background)}
    >
      <Content uris />
    </AtmosphereMetricsContext.Scope>
  }
}

type props = {route: {params: {uris: string}}}

@react.componentWithProps
let make = ({route: {params: {uris}}}: props) => {
  let analytics = PostUi.useAnalytics()
  let features = PostUi.features(analytics)
  if !PostUi.enabled(features, PostUi.atmosphereFlag(features)) {
    <ModerationInboxScreenUi.NotFound />
  } else {
    <LayoutHeaderUi.Screen testID="atmosphereActivityListScreen">
      <LayoutHeaderUi.Outer>
        <LayoutHeaderUi.BackButton />
        <LayoutHeaderUi.Content>
          <LayoutHeaderUi.TitleText>
            {Lingui.trans(Lingui.msg({message: "Activity"}))}
          </LayoutHeaderUi.TitleText>
        </LayoutHeaderUi.Content>
        <LayoutHeaderUi.Slot />
      </LayoutHeaderUi.Outer>
      <ActivityList uris={ActivityListLinks.parseActivityListUris(uris)} />
    </LayoutHeaderUi.Screen>
  }
}

let \"AtmosphereActivityListScreen" = make
