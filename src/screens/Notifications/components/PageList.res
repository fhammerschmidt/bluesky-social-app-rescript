module Style = NativeStyle
module Types = GroupedNotificationTypes
module Rows = PageListRows
module Query = ReactQuery
module Select = GroupedNotificationSelect
module Policy = NotificationUnreadPolicy

type pager = {selectedPage: float}
@module("./PagerView") external usePager: unit => pager = "usePager"

@module("#/lib/hooks/usePostViewTracking")
external usePostViewTracking: [#Notifications] => RescriptAtproto.PostView.t => unknown =
  "usePostViewTracking"

@get external metricCallback: PostUi.analytics => RefreshPillMetrics.metric = "metric"
type logDetails = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logDetails) => unit = "error"

type rowInfo = {item: Rows.row, index: int}
let rowKey = Rows.rowKey

module List = {
  type props = {
    ref: ProfileSectionUi.listRef,
    testID: string,
    style: Style.t,
    onLayout: option<NativeEvents.sizeEvent => unit>,
    onScrolledDownChange: bool => unit,
    headerOffset: float,
    data: array<Rows.row>,
    keyExtractor: Rows.row => string,
    renderItem: rowInfo => React.element,
    @as("ListFooterComponent") footer: option<React.element>,
    refreshing: bool,
    onRefresh: unit => unit,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    onItemSeen: Rows.row => unit,
    contentContainerStyle: Style.t,
    initialNumToRender: float,
    windowSize: float,
    sideBorders: bool,
    removeClippedSubviews: bool,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

module FindFriendsLink = {
  type props = {
    to: {screen: string},
    label: string,
    size: [#tiny],
    color: [#primary_subtle],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module ButtonText = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module SectionHeader = {
  @react.component
  let make = (~section: Rows.section, ~isUnreadAbove) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let gapColor = Root.useRowBackgroundColor(!isUnreadAbove)
    <>
      {section === #earlier && !RowBorders.showRowBorders
        ? <NativeView
            style={Style.Array([
              RescriptUi.ptMd,
              Style.Object(dict{"backgroundColor": JsValue.toUnknown(gapColor)}),
            ])}
          />
        : ReactElements.falseNode}
      <NativeView
        style={Style.Array([
          RescriptUi.pxLg,
          section === #today
            ? RescriptUi.pySm
            : Style.Array([RescriptUi.borderT, RescriptUi.ptMd, RescriptUi.pbSm]),
          RowBorders.showRowBorders ? RescriptUi.borderB : Style.False,
          Style.Object(theme.atoms.border_contrast_low),
        ])}
      >
        <RescriptUi.Text
          accessibilityRole=#header style={Style.Array([RescriptUi.textMd, RescriptUi.fontBold])}
        >
          {React.string(
            section === #today
              ? translate(Lingui.msg({message: "Today", context: "Notifications section header"}))
              : translate(
                  Lingui.msg({message: "Earlier", context: "Notifications section header"}),
                ),
          )}
        </RescriptUi.Text>
      </NativeView>
    </>
  }
}

module NoNotifications = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let isFindContactsEnabled = CountryAllowlist.useIsFindContactsFeatureEnabledBasedOnGeolocation()
    let features = PostUi.features(analytics)
    let canFindContacts =
      AppEnv.isNative &&
      isFindContactsEnabled &&
      !PostUi.enabled(features, PostUi.importContactsSettingsDisable(features))
    <NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapMd])}>
      {React.jsx(
        SvgIconBrandsEnvelopeNotification.\"EnvelopeNotification_Filled_Corner2_Rounded",
        dict{
          "width": JsValue.toUnknown(80),
          "fill": JsValue.toUnknown(RescriptUi.borderColor(theme.atoms.border_contrast_low)),
        },
      )}
      <NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapXs])}>
        <RescriptUi.Text
          accessibilityRole=#header
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.fontSemiBold,
            RescriptUi.leadingSnug,
            RescriptUi.textCenter,
            Style.Object(theme.atoms.text),
          ])}
        >
          {Lingui.trans(Lingui.msg({message: "No notifications yet"}))}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            RescriptUi.textCenter,
            Style.Object(theme.atoms.text_contrast_high),
            Style.Object(dict{"maxWidth": JsValue.toUnknown(201)}),
          ])}
        >
          {Lingui.trans(Lingui.msg({message: "Find some friends to start getting notifications!"}))}
        </RescriptUi.Text>
      </NativeView>
      {canFindContacts
        ? <FindFriendsLink
            to={{screen: "FindContactsSettings"}}
            label={translate(Lingui.msgTag`Find friends`)}
            size=#tiny
            color=#primary_subtle
            style={Style.Array([
              Style.Object(
                dict{"height": JsValue.toUnknown(24), "paddingVertical": JsValue.toUnknown(0)},
              ),
            ])}
          >
            <ButtonText style={Style.Array([RescriptUi.fontMedium])}>
              {Lingui.trans(Lingui.msg({message: "Find friends"}))}
            </ButtonText>
          </FindFriendsLink>
        : ReactElements.falseNode}
    </NativeView>
  }
}

module EmptyMessage = {
  @react.component
  let make = (~feed: Types.feed) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let message = switch feed {
    | #all => translate(Lingui.msgTag`No notifications yet`)
    | #"people-i-follow" => translate(Lingui.msgTag`No notifications from people you follow yet`)
    | #followers => translate(Lingui.msgTag`No followers to show yet`)
    | #conversations => translate(Lingui.msgTag`No replies to show yet`)
    | #activity => ""
    }
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textMd,
        RescriptUi.leadingSnug,
        RescriptUi.textCenter,
        Style.Object(theme.atoms.text_contrast_medium),
      ])}
    >
      {React.string(message)}
    </RescriptUi.Text>
  }
}

module EmptyRow = {
  @react.component
  let make = (~feed, ~containerHeight: float, ~headerOffset: float, ~bottomBarOffset: float) =>
    <NativeView
      style={Style.Array([
        RescriptUi.justifyCenter,
        RescriptUi.pxLg,
        RescriptUi.native(
          Style.Object(
            dict{
              "minHeight": JsValue.toUnknown(
                Math.max(containerHeight - headerOffset - bottomBarOffset, 0.0),
              ),
            },
          ),
        ),
        RescriptUi.web(
          Style.Object(
            dict{
              "minHeight": JsValue.toUnknown(
                "calc(100vh - " ++
                Float.toString(headerOffset) ++
                "px - " ++
                Float.toString(bottomBarOffset) ++ "px)",
              ),
            },
          ),
        ),
      ])}
    >
      {switch feed {
      | #all => <NoNotifications />
      | #activity => <ActivityEmptyMessage />
      | _ => <EmptyMessage feed />
      }}
    </NativeView>
}

type props = {
  feed: Types.feed,
  pageIndex: float,
  headerOffset: float,
  titleHeight: Reanimated.sharedValue<float>,
  seenAt?: Date.t,
  onFirstLoad: (Types.feed, Select.loadedPage) => unit,
  refresh: Types.feed => promise<unit>,
  peek?: GroupedNotificationQueries.peek,
  onLoadingLatestChange?: bool => unit,
  onScrolledDownChange?: bool => unit,
  onEmptyChange?: bool => unit,
}

@react.componentWithProps
let make = (
  {
    feed,
    pageIndex,
    headerOffset,
    titleHeight,
    ?seenAt,
    onFirstLoad,
    refresh,
    ?peek,
    ?onLoadingLatestChange,
    ?onScrolledDownChange,
    ?onEmptyChange,
  }: props,
) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let initialNumToRender = FeedRootUi.useInitialNumToRender()
  let trackPostView = usePostViewTracking(#Notifications)
  let isScreenFocused = ReactNavigation.useIsFocused()
  let isActive = usePager().selectedPage === pageIndex
  let bottomBarOffset = FeedRootUi.useBottomBarOffset()
  let (isPTRing, setIsPTRing) = ReactState.useBoolState(false)
  let (isScrolledDown, setIsScrolledDown) = ReactState.useBoolState(false)
  let (nativeListContainerHeight, setNativeListContainerHeight) = ReactState.useFloatState(0.0)
  let (hasBeenActive, setHasBeenActive) = ReactState.useBoolState(isActive)
  if isActive && !hasBeenActive {
    setHasBeenActive(true)
  }
  let result = GroupedNotificationHooks.useGroupedNotificationsQuery({
    feed,
    enabled: hasBeenActive,
    ?seenAt,
  })
  let data = Query.pagedData(result)->Nullable.toOption
  let isFetched = Query.pagedIsFetched(result)
  let isFetching = Query.pagedIsFetching(result)
  let isError = Query.pagedIsError(result)
  let error = Query.pagedError(result)
  let hasNextPage = Query.pagedHasNextPage(result)
  let isFetchingNextPage = Query.pagedIsFetchingNextPage(result)
  let fetchNextPage = Query.pagedFetchNextPage(result)
  let refetch = Query.pagedRefetch(result)
  let notifications =
    data->Option.mapOr([], data => Array.flatMap(data.pages, page => page.notifications))
  let isEmpty = isFetched && !isError && Array.isEmpty(notifications) && !hasNextPage
  React.useEffect2(() => {
    onEmptyChange->Option.forEach(f => f(isEmpty))
    None
  }, (isEmpty, onEmptyChange))
  let top = data->Option.flatMap(data => data.pages[0])
  React.useEffect3(() => {
    top->Option.forEach(page => onFirstLoad(feed, page))
    None
  }, (feed, top, onFirstLoad))
  let listRef: ProfileSectionUi.listRef = React.useRef(Nullable.null)
  let loadLatest = reason => {
    PostUi.metric(
      analytics,
      "notifications:refresh",
      dict{"tab": JsValue.toUnknown(feed), "reason": JsValue.toUnknown(reason)},
    )
    switch listRef.current {
    | Nullable.Value(list) =>
      AddMembersFlowUi.scrollToOffset(list, {animated: AppEnv.isNative, offset: 0.0})
    | _ => ()
    }
    onLoadingLatestChange->Option.forEach(f => f(true))
    refresh(feed)
    ->JsPromise.finallyDo(() => onLoadingLatestChange->Option.forEach(f => f(false)))
    ->ignore
  }
  let onSoftReset = React.useEffectEvent(() => loadLatest(#softReset))
  React.useEffect2(
    () =>
      isScreenFocused && isActive ? Some(SearchShellUi.listenSoftReset(() => onSoftReset())) : None,
    (isScreenFocused, isActive),
  )
  let isInView = isScreenFocused && isActive
  let isFetchingTop = isFetching && !isFetchingNextPage
  let lastUnreadCheck = Unread.useLastUnreadCheck()
  let showRefreshPill = Policy.isRefreshPillVisible({
    feed,
    isActive: isInView,
    check: lastUnreadCheck,
    peek: Nullable.fromOption(peek),
    top: Nullable.fromOption(
      top->Option.map(page => {
        GroupedNotificationQueries.requestedAt: page.requestedAt,
        newestAt: page.newestAt,
      }),
    ),
    isFetchingTop,
  })
  let onPressRefreshPill = RefreshPillMetrics.useRefreshPillMetrics({
    metric: metricCallback(analytics),
    tab: feed,
    isInView,
    visible: showRefreshPill,
    top: top->Option.map(page => {RefreshPillMetrics.requestedAt: page.requestedAt}),
    isFetchingTop,
    onPress: () => loadLatest(#pill),
  })
  let rows = if Array.isEmpty(notifications) {
    [Rows.getPlaceholderRow({isError, isEmpty})]
  } else {
    let rows = Rows.buildRows(notifications, feed)
    if isError {
      rows->Array.push(Rows.LoadMoreError({key: "loadMoreError"}))->ignore
    }
    rows
  }
  let onRefresh = React.useCallback3(() => {
    PostUi.metric(
      analytics,
      "notifications:refresh",
      dict{"tab": JsValue.toUnknown(feed), "reason": JsValue.toUnknown("pullToRefresh")},
    )
    setIsPTRing(true)
    NativeControl.createAwaitGuard(
      _ => refresh(feed),
      () => setIsPTRing(false),
      safeMessage => {
        logError("Failed to refresh grouped notifications", {safeMessage: safeMessage})
        setIsPTRing(false)
      },
    )()->ignore
  }, (analytics, feed, refresh))
  let onEndReached = React.useCallback4(() => {
    if !isFetching && hasNextPage && !isError {
      NativeControl.createAwaitGuard(
        _ => fetchNextPage(),
        () => (),
        safeMessage =>
          logError("Failed to load more grouped notifications", {safeMessage: safeMessage}),
      )()->ignore
    }
  }, (isFetching, hasNextPage, isError, fetchNextPage))
  let onItemSeen = React.useCallback1(row =>
    switch row {
    | Rows.Notification({notification: Reply({post}) | Mention({post}) | Quote({post})}) =>
      trackPostView(post)->ignore
    | _ => ()
    }
  , [trackPostView])
  <>
    <FeedPageUi.MainScrollProvider>
      <List
        ref=listRef
        testID={"notificationsList-" ++ (feed :> string)}
        style={Style.Array([RescriptUi.flex1])}
        onLayout={AppEnv.isNative
          ? Some(event => setNativeListContainerHeight(event.nativeEvent["layout"].height))
          : None}
        onScrolledDownChange={value => {
          setIsScrolledDown(value)
          onScrolledDownChange->Option.forEach(f => f(value))
        }}
        headerOffset
        data=rows
        keyExtractor=rowKey
        renderItem={({item, index}) =>
          switch item {
          | Section({section}) =>
            <SectionHeader section isUnreadAbove={Rows.isUnreadRow(rows[index - 1])} />
          | Notification({notification, hasDivider}) => <NotificationItem notification hasDivider />
          | FollowersHeader(_) => <NotificationFollowerKinds.FollowedYouHeaderView />
          | Follower({notification, profile}) => <NotificationFollowerKinds notification profile />
          | Loading(_) => <LoadingSkeleton feed />
          | Empty(_) =>
            <EmptyRow feed containerHeight=nativeListContainerHeight headerOffset bottomBarOffset />
          | Error(_) =>
            <ListMembersUi.ErrorMessage
              message={SettingsUtilityUi.cleanError(JsValue.toUnknown(error))}
              onPressTryAgain={Some(() => refetch()->ignore)}
            />
          | LoadMoreError(_) =>
            <ListMembersUi.LoadMoreRetryBtn
              label={translate(
                Lingui.msgTag`There was an issue fetching notifications. Tap here to try again.`,
              )}
              onPress={() => fetchNextPage()->ignore}
            />
          }}
        footer={isFetchingNextPage
          ? Some(
              <NativeView
                style={Style.Array([
                  RescriptUi.ptXl,
                  RowBorders.showRowBorders
                    ? Style.Array([
                        RescriptUi.borderT,
                        Style.Object(theme.atoms.border_contrast_low),
                      ])
                    : Style.False,
                ])}
              >
                <NativeControls.DefaultSpinner />
              </NativeView>,
            )
          : None}
        refreshing=isPTRing
        onRefresh
        onEndReached
        onEndReachedThreshold=2.0
        onItemSeen
        contentContainerStyle={Style.Object(dict{"paddingBottom": JsValue.toUnknown(200)})}
        initialNumToRender
        windowSize=11.0
        sideBorders=false
        removeClippedSubviews=true
      />
    </FeedPageUi.MainScrollProvider>
    <RefreshPill
      visible=showRefreshPill
      isScrolledDown
      headerHeight=headerOffset
      titleHeight
      onPress=onPressRefreshPill
    />
  </>
}

let \"PageList" = make
