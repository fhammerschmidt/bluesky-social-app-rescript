module Style = NativeStyle
module Ui = RescriptUi
module Bar = BottomBarUi
module Navigation = ReactNavigation
let styles = BottomBarStyles.styles

type activeState = {isActive: bool}

module NavItem = {
  @react.component
  let make = (
    ~children: activeState => React.element,
    ~href,
    ~routeName,
    ~navItem: Bar.navItem,
    ~hasNew=?,
    ~notificationCount=?,
    ~onLongPress=?,
  ) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let {currentAccount} = SessionContexts.useSession()
    let currentRoute = Navigation.useNavigationState(NavigationRoutes.getCurrentRoute)
    let name = Navigation.routeName(currentRoute)
    let onBeforePress = React.useCallback2(
      () =>
        PostUi.metricEvent(
          analytics,
          MetricEvent.navClick,
          {item: (navItem :> AppMetricPayloads.navItem), surface: #bottomBar},
        ),
      (analytics, navItem),
    )
    let currentHandle = currentAccount->Option.map(account => account.PersistedSchema.handle)
    let differentProfile =
      name === "Profile" &&
      routeName === "Profile" &&
      NavigationRoutes.profileParams(currentRoute).name !== currentHandle->Option.getUnsafe
    let isActive = if name === "Profile" {
      let profileName = NavigationRoutes.profileParams(currentRoute).name
      NavigationRoutes.isTab(name, routeName) &&
      profileName === (routeName === "Profile" ? currentHandle->Option.getUnsafe : profileName)
    } else {
      NavigationRoutes.isTab(name, routeName)
    }
    <LegacyLink
      href
      style={Style.Array([styles.ctrl, Ui.pbLg])}
      navigationAction={differentProfile ? #push : #navigate}
      ariaRole="link"
      ariaLabel=routeName
      accessible=true
      onBeforePress
      onLongPress=?{onLongPress->Option.map(callback =>
        (_: NativeEvents.gestureResponderEvent) => callback()
      )}
    >
      {children({isActive: isActive})}
      {switch Bar.badge(notificationCount, hasNew) {
      | Bar.Count(notificationCount) =>
        <NativeView
          style={Style.Array([
            styles.notificationCount,
            styles.notificationCountWeb,
            Bar.badgeBackground(theme),
          ])}
          ariaLabel={Bar.webCountLabel(translate, notificationCount)}
        >
          <Typography style=styles.notificationCountLabel>
            {React.string(notificationCount)}
          </Typography>
        </NativeView>
      | Dot => <NativeView style={Style.Array([styles.hasNewBadge, Bar.badgeBackground(theme)])} />
      | NoBadge => React.null
      }}
    </LegacyLink>
  }
}

@react.component
let make = () => {
  let {translate} = Lingui.useLingui()
  let {hasSession, currentAccount} = SessionContexts.useSession()
  let theme = Ui.useTheme()
  let footerTransform = UseMinimalShellTransform.useMinimalShellFooterTransform()
  let {requestSwitchToAccount} = LoggedOutState.useLoggedOutViewControls()
  let closeAll = SettingsRootUi.useCloseAllActiveElements()
  let {footerHeight} = ShellLayout.useShellLayout()
  let hideBorder = UseHideBottomBarBorder.useHideBottomBarBorder()
  let accountControl = Dialog.useDialogControl()
  let profile = Bar.useProfile(currentAccount)
  let width = 26.
  let unreadMessageCount = ListConversations.useUnreadMessageCount()
  let notificationCountStr = Unread.useUnreadNotifications()
  let hasHomeBadge = HomeBadge.useHomeBadge()
  let analytics = PostUi.useAnalytics()
  let {flags: {chatDisabled}} = AgeAssuranceUi.useAgeAssurance()
  let isLabeler = Bar.isLabeler(profile)
  let showSignIn = React.useCallback2((_: NativeEvents.gestureResponderEvent) => {
    closeAll()
    requestSwitchToAccount({requestedAccount: "none"})
  }, (requestSwitchToAccount, closeAll))
  let showCreateAccount = React.useCallback2((_: NativeEvents.gestureResponderEvent) => {
    closeAll()
    requestSwitchToAccount({requestedAccount: "new"})
  }, (requestSwitchToAccount, closeAll))
  let onLongPressProfile = React.useCallback1(
    () => DialogTypes.openControl(accountControl),
    [accountControl],
  )
  <>
    <SwitchAccount control=accountControl />
    <Reanimated.View
      role=#navigation
      style={Style.Array([
        styles.bottomBar,
        styles.bottomBarWeb,
        Style.Object(theme.atoms.bg),
        Bar.bgBorder(theme, hideBorder),
        footerTransform,
      ])}
      onLayout={event => Reanimated.set(footerHeight, event.nativeEvent.layout.height)}
    >
      {if hasSession {
        <>
          <NavItem
            routeName="Home"
            href="/"
            navItem=#home
            hasNew={hasHomeBadge && Eligibility.isFollowingV2HomeDotEnabled(analytics)}
          >
            {({isActive}) =>
              Bar.icon(
                isActive
                  ? SvgIconHomeOpen.\"HomeOpen_Filled_Corner0_Rounded"
                  : SvgIconHomeOpen.\"HomeOpen_Stoke2_Corner0_Rounded",
                ~width=width + 1.,
                ~style=Bar.iconStyle(theme, styles.homeIcon),
                ~ariaHidden=true,
                (),
              )}
          </NavItem>
          <NavItem routeName="Search" href="/search" navItem=#search>
            {({isActive}) =>
              Bar.icon(
                isActive
                  ? SvgIconMagnifyingGlass.\"MagnifyingGlass_Filled_Stroke2_Corner0_Rounded"
                  : SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded",
                ~width=width + 2.,
                ~style=Bar.iconStyle(theme, styles.searchIcon),
                ~ariaHidden=true,
                (),
              )}
          </NavItem>
          {if hasSession {
            <>
              <NavItem
                routeName="Messages"
                href="/messages"
                navItem=#chat
                notificationCount=?{chatDisabled ? None : unreadMessageCount.numUnread}
                hasNew={!chatDisabled && unreadMessageCount.hasNew}
              >
                {({isActive}) =>
                  Bar.icon(
                    isActive
                      ? SvgIconMessage.\"Message_Stroke2_Corner0_Rounded_Filled"
                      : SvgIconMessage.\"Message_Stroke2_Corner0_Rounded",
                    ~width=width - 1.,
                    ~style=Bar.iconStyle(theme, styles.messagesIcon),
                    ~ariaHidden=true,
                    (),
                  )}
              </NavItem>
              <NavItem
                routeName="Notifications"
                href="/notifications"
                navItem=#notifications
                notificationCount=notificationCountStr
              >
                {({isActive}) =>
                  Bar.icon(
                    isActive
                      ? SvgIconBell.\"Bell_Filled_Corner0_Rounded"
                      : SvgIconBell.\"Bell_Stroke2_Corner0_Rounded",
                    ~width,
                    ~style=Bar.iconStyle(theme, styles.bellIcon),
                    ~ariaHidden=true,
                    (),
                  )}
              </NavItem>
              <NavItem
                routeName="Profile"
                href={switch currentAccount {
                | Some(account) =>
                  AvatarPreviewUi.makeProfileLink({did: account.did, handle: account.handle})
                | None => "/"
                }}
                navItem=#profile
                onLongPress=onLongPressProfile
              >
                {({isActive}) =>
                  <NativeView style=styles.ctrlIconSizingWrapper>
                    <NativeView
                      style={Bar.profileFrame(theme, ~isLabeler, ~active=isActive, ~live=None)}
                    >
                      <UserAvatar
                        avatar=?{ReactElements.optionalNullProp(Bar.avatar(profile))}
                        size={width - 3.}
                        kind={Bar.avatarKind(isLabeler)}
                      />
                    </NativeView>
                  </NativeView>}
              </NavItem>
            </>
          } else {
            ReactElements.falseNode
          }}
        </>
      } else {
        <NativeView
          style={Style.Array([
            Ui.wFull,
            Ui.flexRow,
            Ui.alignCenter,
            Ui.justifyBetween,
            Ui.gapSm,
            Style.Object(
              dict{
                "paddingTop": JsValue.toUnknown(14.),
                "paddingBottom": JsValue.toUnknown(14.),
                "paddingLeft": JsValue.toUnknown(14.),
                "paddingRight": JsValue.toUnknown(6.),
              },
            ),
          ])}
        >
          <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapMd])}>
            <StarterPackShareUi.Logo allowVariants=false width=32. />
            <NativeView style={Style.Object(dict{"paddingTop": JsValue.toUnknown(4.)})}>
              <StarterPackShareUi.Logotype width=80. fill={Ui.color(theme.atoms.text)} />
            </NativeView>
          </NativeView>
          <NativeView style={Style.Array([Ui.flexRow, Ui.flexWrap, Ui.gapSm])}>
            <Button
              onPress=showCreateAccount
              label={translate(Lingui.msgTag`Create account`)}
              size=#small
              variant=#solid
              color=#primary
            >
              <Button.Text>{Lingui.trans(Lingui.msgTag`Create account`)}</Button.Text>
            </Button>
            <Button
              onPress=showSignIn
              label={translate(Lingui.msgTag`Sign in`)}
              size=#small
              variant=#solid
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

let \"BottomBarWeb" = make
