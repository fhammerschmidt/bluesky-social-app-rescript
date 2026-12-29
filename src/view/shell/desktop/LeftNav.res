module Style = NativeStyle
module Ui = RescriptUi
@inline let standardWidth = 240.
@inline let minimalWidth = 80.
let \"LEFT_NAV_STANDARD_WIDTH" = standardWidth
let \"LEFT_NAV_MINIMAL_WIDTH" = minimalWidth

type styles = {leftNav: Style.t}

let styles = NativeApi.StyleSheet.create({
  leftNav: Style.Object(
    dict{"left": JsValue.toUnknown("50%"), "width": JsValue.toUnknown(standardWidth)},
  ),
})

@react.component
let make = (~routeName, ~onNavigateTab=?) => {
  let {hasSession, currentAccount} = SessionContexts.useSession()
  let {i18n, translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let {gtMobile} = Breakpoints.useBreakpoints()
  let {state, flags} = AgeAssuranceUi.useAgeAssurance()
  let isMessagesRelatedScreen =
    !AppEnv.isNative && String.startsWith(routeName, "Messages") && state.access === #full
  let {
    leftNavMinimal: leftNavMinimalBreakpoint,
    centerColumnOffset,
  } = Breakpoints.useLayoutBreakpoints()
  let numUnreadNotifications = Unread.useUnreadNotifications()
  let numUnreadMessages = ListConversations.useUnreadMessageCount()
  let moderationInboxUnreadCount =
    ModerationInboxQueries.useModerationInboxUnreadCountQuery()
    ->ReactQuery.observedDataNullable
    ->Nullable.toOption
    ->Option.mapOr(0., data => data.unreadCounts.total)
  let numUnreadModerationInbox = if moderationInboxUnreadCount > 0. {
    Some(
      if moderationInboxUnreadCount >= DrawerUi.unreadCap {
        translate(
          Lingui.msg({
            message: Lingui.macroTemplate`${Lingui.Text(DrawerUi.cap(i18n))}+`,
            comment: "Displayed when the number of notifications exceeds the cap – for example, 99+",
          }),
        )
      } else {
        Lingui.number(i18n, moderationInboxUnreadCount)
      },
    )
  } else {
    None
  }
  let hasHomeBadge = HomeBadge.useHomeBadge()
  let features = PostUi.features(analytics)
  let isAtmosphereEnabled = PostUi.enabled(features, PostUi.atmosphereFlag(features))
  let insets = NativeSafeArea.useInsets()
  let minimal = isMessagesRelatedScreen || leftNavMinimalBreakpoint
  if !hasSession && !gtMobile {
    React.null
  } else {
    let content =
      <>
        {if hasSession {
          <LeftNavProfileCard minimal />
        } else if !minimal {
          <NativeView style={Style.Array([Ui.ptXl])}>
            <NavSignupCard />
          </NativeView>
        } else {
          React.null
        }}
        {if hasSession {
          <>
            <LeftNavItem
              href="/"
              navItem=#home
              onNavigateTab=?onNavigateTab
              minimal
              hasNew={hasHomeBadge && Eligibility.isFollowingV2HomeDotEnabled(analytics)}
            />
            <LeftNavItem href="/search" navItem=#search onNavigateTab=?onNavigateTab minimal />
            <LeftNavItem
              href="/notifications"
              navItem=#notifications
              onNavigateTab=?onNavigateTab
              minimal
              count=numUnreadNotifications
            />
            <LeftNavItem
              href="/messages"
              navItem=#chat
              onNavigateTab=?onNavigateTab
              minimal
              count=?{flags.chatDisabled ? None : numUnreadMessages.numUnread}
              hasNew={!flags.chatDisabled && numUnreadMessages.hasNew}
            />
            {isAtmosphereEnabled
              ? <LeftNavItem
                  href="/atmosphere" navItem=#atmosphere onNavigateTab=?onNavigateTab minimal
                />
              : ReactElements.falseNode}
            <LeftNavItem href="/feeds" navItem=#feeds onNavigateTab=?onNavigateTab minimal />
            <LeftNavItem href="/lists" navItem=#lists onNavigateTab=?onNavigateTab minimal />
            <LeftNavItem href="/saved" navItem=#saved onNavigateTab=?onNavigateTab minimal />
            <LeftNavItem
              href={LeftNavUi.profileHref(currentAccount->Option.getUnsafe)}
              navItem=#profile
              onNavigateTab=?onNavigateTab
              minimal
            />
            <LeftNavItem
              href="/settings"
              navItem=#settings
              onNavigateTab=?onNavigateTab
              minimal
              count=?numUnreadModerationInbox
            />
            <LeftNavComposeButton minimal />
          </>
        } else {
          ReactElements.falseNode
        }}
      </>
    let translateX =
      -(LayoutConstants.centerColumnWidth / 2.) +
      (centerColumnOffset ? LayoutConstants.centerColumnOffset : 0.) + (
        !AppEnv.isNative && isMessagesRelatedScreen && !leftNavMinimalBreakpoint
          ? minimalWidth - standardWidth
          : 0.
      )
    <NativeView
      role=#navigation
      pointerEvents=?{AppEnv.isNative ? Some(#"box-none") : None}
      style={Style.Array([
        Ui.fixed,
        Ui.top0,
        Ui.web(Ui.pLg),
        styles.leftNav,
        Ui.native(Ui.bottom0),
        !hasSession && !minimal
          ? Style.Object(dict{"width": JsValue.toUnknown(245.)})
          : Style.False,
        minimal
          ? Style.Array([
              Style.Object(dict{"width": JsValue.toUnknown(minimalWidth)}),
              !AppEnv.isNative ? Ui.hFull : Style.False,
              Ui.alignCenter,
              Ui.web(Ui.overflowXHidden),
            ])
          : Style.False,
        Ui.web(
          Style.Object(
            dict{
              "maxHeight": JsValue.toUnknown("100vh"),
              "overflowY": JsValue.toUnknown("auto"),
              "scrollbarWidth": JsValue.toUnknown("thin"),
            },
          ),
        ),
        Style.Object(
          dict{
            "transform": JsValue.toUnknown(
              Array.concat(
                [
                  dict{"translateX": JsValue.toUnknown(translateX)},
                  dict{"translateX": JsValue.toUnknown("-100%")},
                ],
                Ui.scrollbarOffsetTransforms,
              ),
            ),
          },
        ),
      ])}
    >
      {if AppEnv.isNative {
        <NativeControls.ScrollView
          style={Style.Array([Ui.flexGrow0, Ui.flexShrink, Ui.wFull])}
          contentContainerStyle={Style.Array([
            Ui.pLg,
            Style.Object(
              dict{
                "paddingTop": JsValue.toUnknown(insets.top + Ui.spaceLg),
                "paddingBottom": JsValue.toUnknown(insets.bottom + Ui.spaceLg),
              },
            ),
          ])}
          showsVerticalScrollIndicator=false
          alwaysBounceVertical=false
        >
          {content}
        </NativeControls.ScrollView>
      } else {
        content
      }}
    </NativeView>
  }
}

let \"DesktopLeftNav" = make
