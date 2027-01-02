module Style = NativeStyle
module Ui = RescriptUi
module Bar = BottomBarUi
module Navigation = ReactNavigation

let styles = BottomBarStyles.styles

module Btn = {
  @react.component
  let make = (
    ~testID=?,
    ~icon,
    ~notificationCount=?,
    ~hasNew=?,
    ~onPress=?,
    ~onLongPress=?,
    ~accessible=?,
    ~accessibilityHint,
    ~accessibilityLabel,
  ) => {
    let theme = Ui.useTheme()
    <PressableScale
      testID=?testID
      style={Style.Array([styles.ctrl, Ui.flex1])}
      onPress=?onPress
      onLongPress=?onLongPress
      accessible=?accessible
      accessibilityLabel
      accessibilityHint
      targetScale=0.8
      accessibilityLargeContentTitle=accessibilityLabel
      accessibilityShowsLargeContentViewer=true
    >
      {icon}
      {switch Bar.badge(notificationCount, hasNew) {
      | Bar.Count(count) =>
        <NativeView
          style={Style.Array([
            styles.notificationCount,
            Ui.roundedFull,
            Bar.badgeBackground(theme),
          ])}
        >
          <Typography style=styles.notificationCountLabel maxFontSizeMultiplier=1.5>
            {React.string(count)}
          </Typography>
        </NativeView>
      | Dot => <NativeView style={Style.Array([styles.hasNewBadge, Bar.badgeBackground(theme)])} />
      | NoBadge => React.null
      }}
    </PressableScale>
  }
}

module MessagesTabMenu = {
  @react.component
  let make = (~control) => {
    let {translate} = Lingui.useLingui()
    let markChats = UpdateAllRead.useUpdateAllRead(
      #accepted,
      {
        onMutate: () =>
          Ui.Toast.showText(translate(Lingui.msgTag`Marked all chats as read`), {kind: #success}),
        onError: _ =>
          Ui.Toast.showText(
            translate(Lingui.msgTag`Failed to mark all chats as read`),
            {kind: #error},
          ),
      },
    )
    let markRequests = UpdateAllRead.useUpdateAllRead(
      #request,
      {
        onMutate: () =>
          Ui.Toast.showText(
            translate(Lingui.msgTag`Marked all requests as read`),
            {kind: #success},
          ),
        onError: _ =>
          Ui.Toast.showText(
            translate(Lingui.msgTag`Failed to mark all requests as read`),
            {kind: #error},
          ),
      },
    )
    let markChats = markChats.mutate
    let markRequests = markRequests.mutate
    <Menu.RootView control>
      <Menu.OuterView showCancel=true>
        <Menu.GroupView>
          <Menu.ItemView
            label={translate(Lingui.msgTag`Mark all chats as read`)} onPress={_ => markChats()}
          >
            <Menu.ItemIconView icon={SvgIconCircleCheck.\"CircleCheck_Stroke2_Corner0_Rounded"} />
            <Menu.ItemTextView>
              {Lingui.trans(Lingui.msgTag`Mark all chats as read`)}
            </Menu.ItemTextView>
          </Menu.ItemView>
          <Menu.ItemView
            label={translate(Lingui.msgTag`Mark all requests as read`)}
            onPress={_ => markRequests()}
          >
            <Menu.ItemIconView icon={SvgIconInbox.\"Inbox_Stroke2_Corner2_Rounded"} />
            <Menu.ItemTextView>
              {Lingui.trans(Lingui.msgTag`Mark all requests as read`)}
            </Menu.ItemTextView>
          </Menu.ItemView>
        </Menu.GroupView>
      </Menu.OuterView>
    </Menu.RootView>
  }
}

let onPressTab = (~navigation, ~dedupe, ~analytics, tab: TabToNavItem.sharedNavTab) => {
  PostUi.metricEvent(
    analytics,
    MetricEvent.navClick,
    {item: (TabToNavItem.navItem(tab) :> AppMetricPayloads.navItem), surface: #bottomBar},
  )
  let state = Navigation.getState(navigation)
  let tabName = (tab :> string)
  switch NavigationRoutes.getTabState(Some(state), tabName) {
  | NavigationRoutes.InsideAtRoot => Events.emitSoftReset()
  | Inside =>
    let name = tabName ++ "Tab"
    let target =
      Navigation.stateRoutes(state)
      ->Array.find(route => Navigation.routeName(route) === name)
      ->Option.flatMap(Navigation.routeState)
      ->Option.flatMap(Navigation.stateKey)
    dedupe(() =>
      switch target {
      | Some(target) if target !== "" =>
        Navigation.dispatch(
          navigation,
          JsObject.copyWithOverrides(
            Navigation.stackPopToTop(),
            dict{"target": JsValue.toUnknown(target)},
          ),
        )
      | _ => Navigation.resetToTab(navigation, {index: 0, routes: [{name: name}]})
      }
    )->ignore
  | Outside => dedupe(() => Navigation.navigate(navigation, tabName ++ "Tab"))->ignore
  }
}

@react.component
let make = (~navigation: Navigation.navigation) => {
  let {hasSession, currentAccount} = SessionContexts.useSession()
  let theme = Ui.useTheme()
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let safeArea = NativeSafeArea.useInsets()
  let {footerHeight} = ShellLayout.useShellLayout()
  let {
    isAtHome,
    isAtSearch,
    isAtNotifications,
    isAtMyProfile,
    isAtMessages,
  } = UseNavigationTabState.useNavigationTabState()
  let numUnreadNotifications = Unread.useUnreadNotifications()
  let numUnreadMessages = ListConversations.useUnreadMessageCount()
  let hasHomeBadge = HomeBadge.useHomeBadge()
  let {flags: {chatDisabled}} = AgeAssuranceUi.useAgeAssurance()
  let footerTransform = UseMinimalShellTransform.useMinimalShellFooterTransform()
  let profile = Bar.useProfile(currentAccount)
  let {requestSwitchToAccount} = LoggedOutState.useLoggedOutViewControls()
  let closeAll = SettingsRootUi.useCloseAllActiveElements()
  let dedupe = UseDedupe.useDedupe(None)
  let accountControl = Dialog.useDialogControl()
  let messagesControl = Menu.useMenuControl()
  let haptics = Haptics.useHaptics()
  let hideBorder = UseHideBottomBarBorder.useHideBottomBarBorder()
  let width = 28.
  let showSignIn = React.useCallback2((_: NativeEvents.gestureResponderEvent) => {
    closeAll()
    requestSwitchToAccount({requestedAccount: "none"})
  }, (requestSwitchToAccount, closeAll))
  let showCreateAccount = React.useCallback2((_: NativeEvents.gestureResponderEvent) => {
    closeAll()
    requestSwitchToAccount({requestedAccount: "new"})
  }, (requestSwitchToAccount, closeAll))
  let pressTab = React.useCallback3(
    tab => onPressTab(~navigation, ~dedupe, ~analytics, tab),
    (navigation, dedupe, analytics),
  )
  let onPressHome = React.useCallback1(
    (_: NativeEvents.gestureResponderEvent) => pressTab(#Home),
    [pressTab],
  )
  let onPressSearch = React.useCallback1(
    (_: NativeEvents.gestureResponderEvent) => pressTab(#Search),
    [pressTab],
  )
  let onPressNotifications = React.useCallback1(
    (_: NativeEvents.gestureResponderEvent) => pressTab(#Notifications),
    [pressTab],
  )
  let onPressProfile = React.useCallback1(
    (_: NativeEvents.gestureResponderEvent) => pressTab(#MyProfile),
    [pressTab],
  )
  let onPressMessages = React.useCallback1(
    (_: NativeEvents.gestureResponderEvent) => pressTab(#Messages),
    [pressTab],
  )
  let onLongPressProfile = React.useCallback2((_: NativeEvents.gestureResponderEvent) => {
    haptics.longPress()
    DialogTypes.openControl(accountControl)
  }, (accountControl, haptics))
  let onLongPressMessages = React.useCallback3((_: NativeEvents.gestureResponderEvent) => {
    if !chatDisabled {
      haptics.longPress()
      DialogTypes.openControl(messagesControl)
    }
  }, (chatDisabled, messagesControl, haptics))
  let (demoMode, _) = SettingsUtilityUi.useDemoMode()
  let live = LiveNowState.useActorStatus(profile)->LiveStatusTypes.isActive
  let isLabeler = Bar.isLabeler(profile)
  <>
    <SwitchAccount control=accountControl />
    <MessagesTabMenu control=messagesControl />
    <Reanimated.View
      style={Style.Array([
        styles.bottomBar,
        Style.Object(theme.atoms.bg),
        Bar.bgBorder(theme, hideBorder),
        Style.Object(
          dict{"paddingBottom": JsValue.toUnknown(Numbers.clamp(safeArea.bottom, 15., 60.))},
        ),
        footerTransform,
      ])}
      onLayout={event => Reanimated.set(footerHeight, event.nativeEvent.layout.height)}
    >
      {if hasSession {
        <>
          <Btn
            testID="bottomBarHomeBtn"
            icon={Bar.icon(
              isAtHome
                ? SvgIconHomeOpen.\"HomeOpen_Filled_Corner0_Rounded"
                : SvgIconHomeOpen.\"HomeOpen_Stoke2_Corner0_Rounded",
              ~width=width + 1.,
              ~style=Bar.iconStyle(theme, styles.homeIcon),
              (),
            )}
            hasNew={hasHomeBadge && Eligibility.isFollowingV2HomeDotEnabled(analytics)}
            onPress=onPressHome
            accessibilityLabel={translate(Lingui.msgTag`Home`)}
            accessibilityHint=""
          />
          <Btn
            icon={Bar.icon(
              isAtSearch
                ? SvgIconMagnifyingGlass.\"MagnifyingGlass_Filled_Stroke2_Corner0_Rounded"
                : SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded",
              ~width=width + 2.,
              ~style=Bar.iconStyle(theme, styles.searchIcon),
              ~testID=?{isAtSearch ? None : Some("bottomBarSearchBtn")},
              (),
            )}
            onPress=onPressSearch
            accessibilityLabel={translate(Lingui.msgTag`Search`)}
            accessibilityHint=""
          />
          <Btn
            testID="bottomBarMessagesBtn"
            icon={Bar.icon(
              isAtMessages
                ? SvgIconMessage.\"Message_Stroke2_Corner0_Rounded_Filled"
                : SvgIconMessage.\"Message_Stroke2_Corner0_Rounded",
              ~width=width - 1.,
              ~style=Bar.iconStyle(theme, styles.feedsIcon),
              (),
            )}
            onPress=onPressMessages
            onLongPress=onLongPressMessages
            notificationCount=?{chatDisabled ? None : numUnreadMessages.numUnread}
            hasNew={!chatDisabled && numUnreadMessages.hasNew}
            accessible=true
            accessibilityLabel={translate(Lingui.msgTag`Chat`)}
            accessibilityHint={Bar.chatHint(translate, numUnreadMessages, chatDisabled)}
          />
          <Btn
            testID="bottomBarNotificationsBtn"
            icon={Bar.icon(
              isAtNotifications
                ? SvgIconBell.\"Bell_Filled_Corner0_Rounded"
                : SvgIconBell.\"Bell_Stroke2_Corner0_Rounded",
              ~width,
              ~style=Bar.iconStyle(theme, styles.bellIcon),
              (),
            )}
            onPress=onPressNotifications
            notificationCount=numUnreadNotifications
            accessible=true
            accessibilityLabel={translate(Lingui.msgTag`Notifications`)}
            accessibilityHint={Bar.notificationsHint(translate, numUnreadNotifications)}
          />
          <Btn
            testID="bottomBarProfileBtn"
            icon={<NativeView style=styles.ctrlIconSizingWrapper>
              <NativeView
                style={Bar.profileFrame(theme, ~isLabeler, ~active=isAtMyProfile, ~live=Some(live))}
              >
                <UserAvatar
                  avatar=?{ReactElements.optionalNullProp(
                    demoMode ? Nullable.make(Demo.\"BOTTOM_BAR_AVI") : Bar.avatar(profile),
                  )}
                  size={width - (isAtMyProfile ? 3. : 2.)}
                  usePlainRNImage=true
                  kind={Bar.avatarKind(isLabeler)}
                  live
                  hideLiveBadge=true
                />
              </NativeView>
            </NativeView>}
            onPress=onPressProfile
            onLongPress=onLongPressProfile
            accessibilityLabel={translate(Lingui.msgTag`Profile`)}
            accessibilityHint=""
          />
        </>
      } else {
        <NativeView
          style={Style.Object(
            dict{
              "width": JsValue.toUnknown("100%"),
              "flexDirection": JsValue.toUnknown("row"),
              "alignItems": JsValue.toUnknown("center"),
              "justifyContent": JsValue.toUnknown("space-between"),
              "paddingTop": JsValue.toUnknown(14.),
              "paddingBottom": JsValue.toUnknown(2.),
              "paddingLeft": JsValue.toUnknown(14.),
              "paddingRight": JsValue.toUnknown(6.),
              "gap": JsValue.toUnknown(8.),
            },
          )}
        >
          <NativeView
            style={Style.Object(
              dict{
                "flexDirection": JsValue.toUnknown("row"),
                "alignItems": JsValue.toUnknown("center"),
                "gap": JsValue.toUnknown(8.),
              },
            )}
          >
            <StarterPackShareUi.Logo allowVariants=false width=28. />
            <NativeView style={Style.Object(dict{"paddingTop": JsValue.toUnknown(4.)})}>
              <StarterPackShareUi.Logotype width=80. fill={Ui.color(theme.atoms.text)} />
            </NativeView>
          </NativeView>
          <NativeView style={Style.Array([Ui.flexRow, Ui.flexWrap, Ui.gapSm])}>
            <Button
              onPress=showCreateAccount
              label={translate(Lingui.msgTag`Create account`)}
              size=#small
              color=#primary
            >
              <Button.Text>{Lingui.trans(Lingui.msgTag`Create account`)}</Button.Text>
            </Button>
            <Button
              onPress=showSignIn
              label={translate(Lingui.msgTag`Sign in`)}
              size=#small
              color=#secondary
            >
              <Button.Text>{Lingui.trans(Lingui.msgTag`Sign in`)}</Button.Text>
            </Button>
          </NativeView>
        </NativeView>
      }}
    </Reanimated.View>
  </>
}

let \"BottomBar" = make
