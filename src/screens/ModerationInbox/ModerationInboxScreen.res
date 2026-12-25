module Q = ModerationInboxQueries
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Ui = ModerationInboxListUi
module Header = LayoutHeaderUi
module Types = InboxModerationTypes

let reportCount = query =>
  query.Bindings.ReactQuery.data
  ->Nullable.toOption
  ->Option.flatMap(data => Ui.reportCount(data.Q.unreadCounts)->Nullable.toOption)
  ->Option.getOr(0.0)

let accountCount = query =>
  query.Bindings.ReactQuery.data
  ->Nullable.toOption
  ->Option.map(data =>
    Ui.subjectsCount(data.Q.unreadCounts)->Nullable.toOption->Option.getOr(0.0) +
      Ui.statusCount(data.Q.unreadCounts)->Nullable.toOption->Option.getOr(0.0)
  )
  ->Option.getOr(0.0)

let knownStanding = standing =>
  switch standing {
  | Some("good") => Some(#good)
  | Some("warning") => Some(#warning)
  | Some("atRisk") => Some(#atRisk)
  | _ => None
  }

let subjectKey = (item: Types.actionedSubject) =>
  if Types.hasDid(item.subject) {
    Types.did(item.subject)
  } else if Types.hasUri(item.subject) {
    Types.uri(item.subject)
  } else {
    let suffix = switch item.latestAction
    ->Nullable.toOption
    ->Option.flatMap(action => Ui.actionId(action)->Nullable.toOption) {
    | Some(id) => Float.toString(id)
    | None => item.createdAt
    }
    `${item.src}:${suffix}`
  }

module InboxEmptyState = {
  type props = {message: string}

  let \"InboxEmptyState" = React.component(({message}: props) => {
    let t = RescriptUi.useTheme()
    <Ui.EmptyState
      icon=SvgIconInbox.\"Inbox_Stroke2_Corner2_Rounded_Large"
      iconSize=#"4xl"
      iconColor={RescriptUi.color(t.atoms.text_contrast_medium)}
      message
      textStyle={Style.Array([Style.Object(t.atoms.text_contrast_medium), RescriptUi.fontMedium])}
      style={Style.Array([RescriptUi.flex1, RescriptUi.justifyCenter])}
    />
  })

  let make = \"InboxEmptyState"
}

module YourReports = {
  type props = {}

  let \"YourReports" = React.component((_: props) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let (isPTRing, setIsPTRing) = Bindings.ReactState.useBoolState(false)
    let (filter, setFilter): (Q.filter, Q.filter => unit) = Bindings.ReactState.useVariantState(
      #all,
    )
    let reportsQuery = Q.useModerationInboxReportsQuery(filter)
    let unreadCountQuery = Q.useModerationInboxUnreadCountQuery()
    let markSeen = Q.useUpdateModerationInboxSeenMutation(None)
    let reports =
      reportsQuery.data
      ->Nullable.toOption
      ->Option.map(data => data.pages->Array.flatMap(page => page.Q.reports))
      ->Option.getOr([])
    let hasUnread = reportCount(unreadCountQuery) > 0.0
    let isLoading = reportsQuery.isLoading
    let isEmpty =
      typeof(reportsQuery.data) != #undefined &&
      reports->Array.length == 0 &&
      !Bindings.JsValue.isTruthy(reportsQuery.error)
    let hideFilterMenu = isEmpty && filter == #all
    let onRefresh = Bindings.NativeControl.createAwaitFinallyGuard(
      () => setIsPTRing(true),
      () => Promise.all([reportsQuery.refetch(), unreadCountQuery.refetch()]),
      error => Ui.logError("Failed to refresh moderation inbox reports", {error: error}),
      () => setIsPTRing(false),
    )
    let onEndReached = Bindings.NativeControl.createSelectedAwaitGuard(_ =>
      reportsQuery.isFetchingNextPage ||
      !reportsQuery.hasNextPage ||
      Bindings.JsValue.isTruthy(reportsQuery.error)
        ? None
        : Some({
            start: () => reportsQuery.fetchNextPage(),
            onSuccess: () => (),
            onFailure: error =>
              Ui.logError("Failed to load more moderation inbox reports", {error: error}),
          })
    )
    let listHeader =
      <RescriptUi.LayoutCenter>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.justifyBetween,
            RescriptUi.gapLg,
            RescriptUi.pxLg,
            RescriptUi.pySm,
            RescriptUi.borderB,
            Style.Object(t.atoms.border_contrast_low),
            Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(48)}),
          ])}
        >
          <FilterMenu tab=#reports filter setFilter />
          {hasUnread
            ? React.jsx(
                Ui.simpleInlineLink,
                dict{
                  "label": Bindings.JsValue.toUnknown(l(Lingui.msgTag`Mark all reports as read`)),
                  "style": Bindings.JsValue.toUnknown([
                    RescriptUi.textMd,
                    Style.Object(t.atoms.text),
                  ]),
                  ...DmStatusUi.createStaticClick(() => {
                    PostUi.metric(
                      ax,
                      "moderation:inbox:markAllAsRead",
                      dict{"tab": Bindings.JsValue.toUnknown("reports")},
                    )
                    markSeen.mutate({sections: ["reports"]})
                    ()
                  }),
                  "children": Bindings.JsValue.toUnknown(
                    Lingui.trans(Lingui.msgTag`Mark all as read`),
                  ),
                },
              )
            : Bindings.ReactElements.undefined}
        </Bindings.NativeView>
      </RescriptUi.LayoutCenter>
    <Ui.List
      data=reports
      keyExtractor={report => Float.toString(report.Types.id)}
      refreshing=isPTRing
      onRefresh={() => onRefresh()->ignore}
      renderItem={({item}) => <YourReportRow report=item />}
      listHeaderComponent={hideFilterMenu || isLoading ? None : Some(listHeader)}
      listEmptyComponent={isLoading
        ? Some(
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.flex1,
                RescriptUi.alignCenter,
                RescriptUi.justifyCenter,
              ])}
            >
              <SettingsActivityUi.Loader size=#xl />
            </Bindings.NativeView>,
          )
        : isEmpty
        ? Some(
          <InboxEmptyState
            message={filter == #all
              ? l(Lingui.msgTag`You haven’t reported anything yet`)
              : l(Lingui.msgTag`No reports match this filter`)}
          />,
        )
        : None}
      contentContainerStyle={isEmpty || isLoading ? RescriptUi.flexGrow : Style.Undefined}
      listFooterComponent={<Ui.ListFooter
        style=RescriptUi.borderT0
        isFetchingNextPage=reportsQuery.isFetchingNextPage
        hasNextPage=reportsQuery.hasNextPage
        error={ModerationInboxScreenUi.cleanError(Bindings.JsValue.toUnknown(reportsQuery.error))}
        onRetry=reportsQuery.fetchNextPage
      />}
      onEndReached={() => onEndReached()->ignore}
      onEndReachedThreshold=4.0
      desktopFixedHeight=true
      sideBorders=false
    />
  })

  let make = \"YourReports"
}

module YourAccount = {
  type props = {autoOpenStatus: bool, onStatusOpened: unit => unit}

  let \"YourAccount" = React.component(({autoOpenStatus, onStatusOpened}: props) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let (isPTRing, setIsPTRing) = Bindings.ReactState.useBoolState(false)
    let (filter, setFilter): (Q.filter, Q.filter => unit) = Bindings.ReactState.useVariantState(
      #all,
    )
    let actionedSubjectsQuery = Q.useModerationInboxActionedSubjectsQuery(filter)
    let invalidateInbox = Q.useModerationInboxCacheMutation()
    let accountStatusQuery = Q.useModerationInboxAccountStatusQuery()
    let unreadCountQuery = Q.useModerationInboxUnreadCountQuery()
    let markSeen = Q.useUpdateModerationInboxSeenMutation(None)
    let accountStanding =
      accountStatusQuery.data->Nullable.toOption->Option.map(data => data.standing)->knownStanding
    let subjects =
      actionedSubjectsQuery.data
      ->Nullable.toOption
      ->Option.map(data => data.pages->Array.flatMap(page => page.Q.subjects))
      ->Option.getOr([])
    let isLoading = actionedSubjectsQuery.isLoading
    let isEmpty =
      typeof(actionedSubjectsQuery.data) != #undefined &&
      subjects->Array.length == 0 &&
      !Bindings.JsValue.isTruthy(actionedSubjectsQuery.error)
    let hideFilterMenu = isEmpty && filter == #all
    let hasUnread = accountCount(unreadCountQuery) > 0.0
    let onRefresh = Bindings.NativeControl.createAwaitFinallyGuard(
      () => setIsPTRing(true),
      () => invalidateInbox(None),
      error => Ui.logError("Failed to refresh moderation inbox account", {error: error}),
      () => setIsPTRing(false),
    )
    let onEndReached = Bindings.NativeControl.createSelectedAwaitGuard(_ =>
      actionedSubjectsQuery.isFetchingNextPage ||
      !actionedSubjectsQuery.hasNextPage ||
      Bindings.JsValue.isTruthy(actionedSubjectsQuery.error)
        ? None
        : Some({
            start: () => actionedSubjectsQuery.fetchNextPage(),
            onSuccess: () => (),
            onFailure: error =>
              Ui.logError("Failed to load more moderation inbox actions", {error: error}),
          })
    )
    let listHeader =
      <RescriptUi.LayoutCenter>
        {!hideFilterMenu
          ? <Bindings.NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.justifyBetween,
                RescriptUi.gapLg,
                RescriptUi.pxLg,
                RescriptUi.pySm,
                RescriptUi.borderB,
                Style.Object(t.atoms.border_contrast_low),
                Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(48)}),
              ])}
            >
              <FilterMenu tab=#account filter setFilter />
              {hasUnread
                ? React.jsx(
                    Ui.simpleInlineLink,
                    dict{
                      "label": Bindings.JsValue.toUnknown(
                        l(Lingui.msgTag`Mark all actions as read`),
                      ),
                      "style": Bindings.JsValue.toUnknown([
                        RescriptUi.textMd,
                        Style.Object(t.atoms.text),
                      ]),
                      ...DmStatusUi.createStaticClick(() => {
                        PostUi.metric(
                          ax,
                          "moderation:inbox:markAllAsRead",
                          dict{"tab": Bindings.JsValue.toUnknown("account")},
                        )
                        markSeen.mutate({sections: ["subjects", "accountStatus"]})
                        ()
                      }),
                      "children": Bindings.JsValue.toUnknown(
                        Lingui.trans(Lingui.msgTag`Mark all as read`),
                      ),
                    },
                  )
                : Bindings.ReactElements.undefined}
            </Bindings.NativeView>
          : Bindings.ReactElements.undefined}
        {switch accountStanding {
        | Some(status) =>
          <AccountStatus
            status
            enforcement=?{AccountData.getAccountEnforcement(
              Bindings.JsValue.toUnknown(accountStatusQuery.data),
            )}
            hasActiveStrikes=?{AccountData.getHasActiveStrikes(
              Bindings.JsValue.toUnknown(accountStatusQuery.data),
            )}
            autoOpen=autoOpenStatus
            onAutoOpen=onStatusOpened
          />
        | None => Bindings.ReactElements.undefined
        }}
      </RescriptUi.LayoutCenter>
    <Ui.List
      data=subjects
      keyExtractor=subjectKey
      refreshing=isPTRing
      onRefresh={() => onRefresh()->ignore}
      renderItem={({item}) =>
        <RescriptUi.LayoutCenter>
          <YourAccountRow item unread={!item.isRead} />
        </RescriptUi.LayoutCenter>}
      listHeaderComponent={Some(listHeader)}
      listEmptyComponent={isLoading
        ? Some(
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.flex1,
                RescriptUi.alignCenter,
                RescriptUi.justifyCenter,
              ])}
            >
              <SettingsActivityUi.Loader size=#xl />
            </Bindings.NativeView>,
          )
        : isEmpty
        ? Some(
          <InboxEmptyState
            message={filter == #all
              ? l(Lingui.msgTag`No actions against you`)
              : l(Lingui.msgTag`No actions match this filter`)}
          />,
        )
        : None}
      contentContainerStyle={isEmpty || isLoading ? RescriptUi.flexGrow : Style.Undefined}
      listFooterComponent={<Ui.ListFooter
        style=RescriptUi.borderT0
        isFetchingNextPage=actionedSubjectsQuery.isFetchingNextPage
        hasNextPage=actionedSubjectsQuery.hasNextPage
        error={ModerationInboxScreenUi.cleanError(
          Bindings.JsValue.toUnknown(actionedSubjectsQuery.error),
        )}
        onRetry=actionedSubjectsQuery.fetchNextPage
      />}
      onEndReached={() => onEndReached()->ignore}
      onEndReachedThreshold=4.0
      desktopFixedHeight=true
      sideBorders=false
    />
  })

  let make = \"YourAccount"
}

@react.component
let make = () => {
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let navigation = Bindings.ReactNavigation.useNavigation()
  let route = Ui.useRoute()
  let isFocused = Bindings.ReactNavigation.useIsFocused()
  let params = route.params->Nullable.toOption
  let showAccountStatus = params->Option.flatMap(p => p.status) === Some("open")
  let routeTab = showAccountStatus
    ? "account"
    : params->Option.flatMap(p => p.tab->Nullable.toOption)->Option.getOr("reports")
  let initialPage = routeTab == "account" ? 1 : 0
  let pagerRef = React.useRef(Null.null)
  let currentPage = React.useRef(initialPage)
  React.useEffect1(() => {
    let page = routeTab == "account" ? 1 : 0
    if currentPage.current != page {
      currentPage.current = page
      switch pagerRef.current {
      | Null.Value(pager) => Ui.setPage(pager, page)
      | _ => ()
      }
    }
    None
  }, [routeTab])
  let onPageSelected = index => {
    currentPage.current = index
    let tab = index == 1 ? "account" : "reports"
    if showAccountStatus && tab == "reports" {
      Bindings.ReactNavigation.replaceParams(navigation, {"tab": tab})
    } else {
      Bindings.ReactNavigation.setParams(navigation, {"tab": tab})
    }
  }
  let unreadCountQuery = Q.useModerationInboxUnreadCountQuery()
  Bindings.ReactNavigation.useFocusEffect(
    React.useCallback2(
      () =>
        PostUi.metric(
          ax,
          "moderation:inbox:view",
          dict{"tab": Bindings.JsValue.toUnknown(routeTab)},
        ),
      (ax, routeTab),
    ),
  )
  <Header.Screen testID="moderationInboxScreen">
    <Ui.Pager
      ref=pagerRef
      testID="moderationInboxPager"
      initialPage
      onPageSelected
      renderTabBar={props =>
        <RescriptUi.LayoutCenter>
          <Header.Outer noBottomBorder=true>
            <Header.BackButton />
            <Header.Content align=#left>
              <Header.TitleText>{Lingui.trans(Lingui.msgTag`Moderation inbox`)}</Header.TitleText>
            </Header.Content>
            <Header.Slot>
              <Ui.SettingsLink
                testID="moderationInboxSettingsBtn"
                to={{screen: "ModerationInboxSettings"}}
                label={l(Lingui.msgTag`Moderation inbox settings`)}
                size=#small
                variant=#ghost
                color=#secondary
                shape=#round
                style={Style.Array([RescriptUi.justifyCenter])}
              >
                <Ui.SettingsIcon
                  icon=SvgIconSettings.\"SettingsGear2_Stroke2_Corner0_Rounded" size=#lg
                />
              </Ui.SettingsLink>
            </Header.Slot>
          </Header.Outer>
          {React.jsx(
            Ui.tabBar,
            dict{
              "testID": Bindings.JsValue.toUnknown("moderationInboxTabs"),
              "items": Bindings.JsValue.toUnknown([
                l(Lingui.msgTag`Your reports`),
                l(Lingui.msgTag`Your account`),
              ]),
              "unread": Bindings.JsValue.toUnknown([
                reportCount(unreadCountQuery) > 0.0,
                accountCount(unreadCountQuery) > 0.0,
              ]),
              "align": Bindings.JsValue.toUnknown("left"),
              ...props,
            },
          )}
        </RescriptUi.LayoutCenter>}
    >
      <YourReports />
      <YourAccount
        autoOpenStatus={showAccountStatus && isFocused}
        onStatusOpened={() =>
          Bindings.ReactNavigation.replaceParams(navigation, {"tab": "account"})}
      />
    </Ui.Pager>
  </Header.Screen>
}

let \"ModerationInboxScreen" = make
