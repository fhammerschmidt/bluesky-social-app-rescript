module Style = NativeStyle
module Ui = RescriptUi
module Navigation = ReactNavigation

module ProfileCardView = {
  @react.component
  let make = (~account: SessionAccount.t, ~onPressProfile, ~onPressShare=?) => {
    let {translate, i18n} = Lingui.useLingui()
    let theme = Ui.useTheme()
    let profile =
      ProfileQueries.useProfileQuery({did: Some(account.did)})->ReactQuery.fullNullableData
    let live = LiveNowState.useActorStatus(profile)->LiveStatusTypes.isActive
    let displayName =
      profile
      ->Nullable.toOption
      ->Option.flatMap(ProfileModeration.displayName)
      ->Option.filter(name => name !== "")
      ->Option.getOr(account.handle)
    let isLabeler = BottomBarUi.isLabeler(profile)
    <NativeControls.TouchableOpacity
      testID="profileCardButton"
      accessibilityLabel={translate(Lingui.msgTag`Profile`)}
      accessibilityHint={translate(Lingui.msgTag`Navigates to your profile`)}
      onPress=onPressProfile
      style={Style.Array([Ui.gapSm, Ui.prLg])}
    >
      <UserAvatar
        size=52.
        avatar=?{ReactElements.optionalNullProp(BottomBarUi.avatar(profile))}
        usePlainRNImage=true
        kind={BottomBarUi.avatarKind(isLabeler)}
        live
      />
      <NativeView style={Style.Array([Ui.gap2xs])}>
        <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapXs, Ui.flex1])}>
          <Typography
            emoji=true
            style={Style.Array([Ui.fontBold, Ui.textXl, Ui.mt2xs, Ui.leadingTight, Ui.flexShrink])}
            numberOfLines=1.
          >
            {React.string(displayName)}
          </Typography>
          {switch profile {
          | Nullable.Value(profile) => <ProfileBadges profile size=#lg />
          | _ => React.null
          }}
          {switch onPressShare {
          | Some(onPressShare) =>
            <NativePressable.Pressed
              accessibilityRole=#button
              accessibilityLabel={translate(Lingui.msgTag`Invite friends`)}
              accessibilityHint={translate(
                Lingui.msgTag`Opens the invite friends sheet to share your profile`,
              )}
              onPress=onPressShare
              hitSlop=8.
              style={({pressed}) => Style.Array([
                Ui.mlAuto,
                Style.Object(
                  dict{
                    "width": JsValue.toUnknown(32.),
                    "height": JsValue.toUnknown(32.),
                    "borderRadius": JsValue.toUnknown(16.),
                    "backgroundColor": JsValue.toUnknown(theme.palette.contrast_50),
                    "alignItems": JsValue.toUnknown("center"),
                    "justifyContent": JsValue.toUnknown("center"),
                    "opacity": JsValue.toUnknown(pressed ? 0.7 : 1.),
                  },
                ),
              ])}
            >
              {React.jsx(
                SvgIconArrow.\"ArrowShareRight_Stroke2_Corner2_Rounded",
                dict{
                  "width": JsValue.toUnknown(16.),
                  "height": JsValue.toUnknown(16.),
                  "fill": JsValue.toUnknown(theme.palette.primary_500),
                },
              )}
            </NativePressable.Pressed>
          | None => ReactElements.falseNode
          }}
        </NativeView>
        <Typography
          emoji=true
          style={Style.Array([
            Style.Object(theme.atoms.text_contrast_medium),
            Ui.textMd,
            Ui.leadingTight,
          ])}
          numberOfLines=1.
        >
          {React.string(Handles.sanitizeHandle(account.handle, Some("@"), None))}
        </Typography>
      </NativeView>
      <Typography style={Style.Array([Ui.textMd, Style.Object(theme.atoms.text_contrast_medium)])}>
        {Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroElementTemplate`<0>${Lingui.Element(
              React.string(
                DrawerUi.useFormattedCount(
                  i18n,
                  DrawerUi.countOrZero(profile, ProfileModeration.followersCount),
                ),
              ),
            )}</0> ${Lingui.Element(
              React.string(
                Lingui.pluralText(
                  DrawerUi.positiveCount(profile, ProfileModeration.followersCount),
                  {one: "follower", other: "followers"},
                ),
              ),
            )}`,
          }),
          dict{
            "0": <Typography style={Style.Array([Ui.textMd, Ui.fontSemiBold])}>
              {React.null}
            </Typography>,
          },
        )}
        {React.string(" ")}
        {React.string("·")}
        {React.string(" ")}
        {Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroElementTemplate`<0>${Lingui.Element(
              React.string(
                DrawerUi.useFormattedCount(
                  i18n,
                  DrawerUi.countOrZero(profile, ProfileModeration.followsCount),
                ),
              ),
            )}</0> ${Lingui.Element(
              React.string(
                Lingui.pluralText(
                  DrawerUi.positiveCount(profile, ProfileModeration.followsCount),
                  {one: "following", other: "following"},
                ),
              ),
            )}`,
          }),
          dict{
            "0": <Typography style={Style.Array([Ui.textMd, Ui.fontSemiBold])}>
              {React.null}
            </Typography>,
          },
        )}
      </Typography>
    </NativeControls.TouchableOpacity>
  }
}

module ProfileCard = {
  let make = React.memo(ProfileCardView.make)
}

let \"DrawerProfileCard" = ProfileCard.make

module MenuItem = {
  @react.component
  let make = (~icon, ~label, ~count=?, ~bold=?, ~beta=?, ~onPress, ~accessibilityHint=?) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let accessLabel =
      beta === Some(true)
        ? translate(Lingui.msg({message: Lingui.macroTemplate`${Lingui.Text(label)}, Beta`}))
        : label
    <Button.Render
      testID={"menuItemButton-" ++ label}
      onPress
      accessibilityRole="tab"
      accessibilityHint=?accessibilityHint
      label=accessLabel
    >
      {ReactElements.RenderChild.renderer(({hovered, pressed}: Button.context) =>
        <NativeView
          style={Style.Array([
            Ui.flex1,
            Ui.flexRow,
            Ui.alignCenter,
            Ui.gapMd,
            Ui.pyMd,
            Ui.pxXl,
            hovered || pressed ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
          ])}
        >
          <NativeView style={Style.Array([Ui.relative])}>
            {icon}
            {switch count {
            | Some(count) if count !== "" =>
              <NativeView
                style={Style.Array([
                  Ui.absolute,
                  Ui.inset0,
                  Ui.alignEnd,
                  Style.Object(
                    dict{
                      "top": JsValue.toUnknown(-4.),
                      "right": JsValue.toUnknown(-DrawerUi.gapSmValue),
                    },
                  ),
                ])}
              >
                <NativeView
                  style={Style.Array([
                    Ui.roundedFull,
                    Style.Object(
                      dict{
                        "right": JsValue.toUnknown(String.length(count) === 1 ? 6. : 0.),
                        "paddingHorizontal": JsValue.toUnknown(4.),
                        "paddingVertical": JsValue.toUnknown(1.),
                        "backgroundColor": JsValue.toUnknown(theme.palette.primary_500),
                      },
                    ),
                  ])}
                >
                  <Typography
                    style={Style.Array([
                      Ui.textXs,
                      Ui.leadingTight,
                      Ui.fontSemiBold,
                      Style.Object(
                        dict{
                          "fontVariant": JsValue.toUnknown(["tabular-nums"]),
                          "color": JsValue.toUnknown(Ui.white(theme.palette)),
                        },
                      ),
                    ])}
                    numberOfLines=1.
                  >
                    {React.string(count)}
                  </Typography>
                </NativeView>
              </NativeView>
            | _ => React.null
            }}
          </NativeView>
          <NativeView style={Style.Array([Ui.flex1, Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
            <Typography
              style={Style.Array([
                Ui.flexShrink,
                Ui.text2xl,
                switch bold {
                | Some(true) => Ui.fontBold
                | Some(false) => Style.False
                | None => Style.Undefined
                },
                Ui.web(Ui.leadingSnug),
              ])}
              numberOfLines=1.
            >
              {React.string(label)}
            </Typography>
            {beta === Some(true) ? <BetaTag /> : ReactElements.falseNode}
          </NativeView>
        </NativeView>
      )}
    </Button.Render>
  }
}

type entry = Search | Home | Chat | Atmosphere | Feeds | Lists | Bookmarks | Profile

let useMenuEntry = (entry, active, onPress) => {
  let {translate} = Lingui.useLingui()
  let theme = Ui.useTheme()
  let active = active->Option.getOr(false)
  let (icon, label, bold, beta) = switch entry {
  | Search => (
      active
        ? SvgIconMagnifyingGlass.\"MagnifyingGlass_Filled_Stroke2_Corner0_Rounded"
        : SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded",
      translate(Lingui.msgTag`Explore`),
      Some(active),
      None,
    )
  | Home => (
      active
        ? SvgIconHome.\"HomeOpen_Filled_Corner0_Rounded"
        : SvgIconHome.\"HomeOpen_Stroke2_Corner0_Rounded",
      translate(Lingui.msgTag`Home`),
      Some(active),
      None,
    )
  | Chat => (
      active
        ? SvgIconMessage.\"Message_Stroke2_Corner0_Rounded_Filled"
        : SvgIconMessage.\"Message_Stroke2_Corner0_Rounded",
      translate(Lingui.msgTag`Chat`),
      Some(active),
      None,
    )
  | Atmosphere => (
      SvgIconEarth.\"Earth_Stroke2_Corner0_Rounded",
      translate(Lingui.msgTag`Atmosphere`),
      Some(active),
      Some(true),
    )
  | Feeds => (
      active
        ? SvgIconHashtag.\"Hashtag_Filled_Corner0_Rounded"
        : SvgIconHashtag.\"Hashtag_Stroke2_Corner0_Rounded",
      translate(Lingui.msgTag`Feeds`),
      Some(active),
      None,
    )
  | Lists => (
      SvgIconBulletList.\"BulletList_Stroke2_Corner0_Rounded",
      translate(Lingui.msgTag`Lists`),
      None,
      None,
    )
  | Bookmarks => (
      active
        ? SvgIconBookmark.\"Bookmark_Filled_Corner0_Rounded"
        : SvgIconBookmark.\"Bookmark_Stroke2_Corner0_Rounded",
      translate(Lingui.msg({message: "Saved", context: "link to bookmarks screen"})),
      None,
      None,
    )
  | Profile => (
      active
        ? SvgIconUserCircle.\"UserCircle_Filled_Corner0_Rounded"
        : SvgIconUserCircle.\"UserCircle_Stroke2_Corner0_Rounded",
      translate(Lingui.msgTag`Profile`),
      None,
      None,
    )
  }
  <MenuItem icon={DrawerUi.icon(icon, theme)} label bold=?bold beta=?beta onPress />
}

module SearchItem = {
  @react.component
  let make = (~isActive, ~onPress) => useMenuEntry(Search, Some(isActive), onPress)

  let make = React.memo(make)
}

module HomeItem = {
  @react.component
  let make = (~isActive, ~onPress) => useMenuEntry(Home, Some(isActive), onPress)

  let make = React.memo(make)
}

module ChatItem = {
  @react.component
  let make = (~isActive, ~onPress) => useMenuEntry(Chat, Some(isActive), onPress)

  let make = React.memo(make)
}

module AtmosphereItem = {
  @react.component
  let make = (~isActive, ~onPress) => useMenuEntry(Atmosphere, Some(isActive), onPress)
}

module FeedsItem = {
  @react.component
  let make = (~isActive, ~onPress) => useMenuEntry(Feeds, Some(isActive), onPress)

  let make = React.memo(make)
}

module ListsItem = {
  @react.component
  let make = (~onPress) => useMenuEntry(Lists, None, onPress)

  let make = React.memo(make)
}

module BookmarksItem = {
  @react.component
  let make = (~isActive, ~onPress) => useMenuEntry(Bookmarks, Some(isActive), onPress)

  let make = React.memo(make)
}

module ProfileItem = {
  @react.component
  let make = (~isActive, ~onPress) => useMenuEntry(Profile, Some(isActive), onPress)

  let make = React.memo(make)
}

module NotificationsItem = {
  @react.component
  let make = (~isActive, ~onPress) => {
    let {translate} = Lingui.useLingui()
    let theme = Ui.useTheme()
    let count = Unread.useUnreadNotifications()
    // Match the source React Compiler cache, which keys its standalone plural on count.
    let accessibilityHint = React.useMemo1(
      () => BottomBarUi.notificationsHint(Lingui.translate(Lingui.global, _), count),
      [count],
    )
    <MenuItem
      icon={DrawerUi.icon(
        isActive
          ? SvgIconBell.\"Bell_Filled_Corner0_Rounded"
          : SvgIconBell.\"Bell_Stroke2_Corner0_Rounded",
        theme,
      )}
      label={translate(Lingui.msgTag`Notifications`)}
      accessibilityHint
      count
      bold=isActive
      onPress
    />
  }

  let make = React.memo(make)
}

module SettingsItem = {
  @react.component
  let make = (~onPress) => {
    let {translate, i18n} = Lingui.useLingui()
    let theme = Ui.useTheme()
    let unreadCount =
      ModerationInboxQueries.useModerationInboxUnreadCountQuery()
      ->ReactQuery.observedDataNullable
      ->Nullable.toOption
      ->Option.mapOr(0., data => data.unreadCounts.total)
    let count = if unreadCount > 0. {
      Some(
        if unreadCount >= DrawerUi.unreadCap {
          translate(
            Lingui.msg({
              message: Lingui.macroTemplate`${Lingui.Text(DrawerUi.cap(i18n))}+`,
              comment: "Displayed when the number of notifications exceeds the cap – for example, 99+",
            }),
          )
        } else {
          Lingui.number(i18n, unreadCount)
        },
      )
    } else {
      None
    }
    let accessibilityHint = React.useMemo1(
      () =>
        unreadCount > 0.
          ? Lingui.pluralText(unreadCount, {one: "# unread update", other: "# unread updates"})
          : "",
      [unreadCount],
    )
    <MenuItem
      icon={DrawerUi.icon(SvgIconSettings.\"SettingsGear2_Stroke2_Corner0_Rounded", theme)}
      label={translate(Lingui.msgTag`Settings`)}
      count=?count
      accessibilityHint
      onPress
    />
  }

  let make = React.memo(make)
}

module ExtraLinks = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let theme = Ui.useTheme()
    let logoVariant = HomeHeaderUi.useLogoVariant()
    <NativeView style={Style.Array([Ui.flexCol, Ui.gapMd, Ui.flexWrap])}>
      <Link.InlineText
        style={Style.Array([Ui.textMd])}
        label={translate(Lingui.msgTag`Terms of Service`)}
        to={Link.Path("https://bsky.social/about/support/tos")}
      >
        {Lingui.trans(Lingui.msgTag`Terms of Service`)}
      </Link.InlineText>
      <Link.InlineText
        style={Style.Array([Ui.textMd])}
        label={translate(Lingui.msgTag`Privacy Policy`)}
        to={Link.Path("https://bsky.social/about/support/privacy-policy")}
      >
        {Lingui.trans(Lingui.msgTag`Privacy Policy`)}
      </Link.InlineText>
      {logoVariant === "kawaii"
        ? <Typography style={Style.Object(theme.atoms.text_contrast_medium)}>
            {Lingui.transWithComponents(
              Lingui.msg({message: "Logo by <0>@sawaratsuki.bsky.social</0>"}),
              dict{
                "0": <Link.InlineText
                  style={Style.Array([Ui.textMd])}
                  to={Link.Path("/profile/sawaratsuki.bsky.social")}
                  label="@sawaratsuki.bsky.social"
                >
                  {React.null}
                </Link.InlineText>,
              },
            )}
          </Typography>
        : ReactElements.falseNode}
    </NativeView>
  }
}

module Footer = {
  @react.component
  let make = (~onPressFeedback, ~onPressHelp) => {
    let {translate} = Lingui.useLingui()
    let insets = NativeSafeArea.useInsets()
    <NativeView
      style={Style.Array([
        Ui.flexRow,
        Ui.gapSm,
        Ui.flexWrap,
        Ui.plXl,
        Ui.ptMd,
        Style.Object(
          dict{
            "paddingBottom": JsValue.toUnknown(
              Math.max(insets.bottom + Ui.tokenSpaceXs, Ui.spaceXl),
            ),
          },
        ),
      ])}
    >
      <Button
        label={translate(Lingui.msgTag`Send feedback`)}
        size=#small
        variant=#solid
        color=#secondary
        onPress=onPressFeedback
      >
        <Button.Icon icon={SvgIconMessage.\"Message_Stroke2_Corner0_Rounded"} position=#left />
        <Button.Text>{Lingui.trans(Lingui.msgTag`Feedback`)}</Button.Text>
      </Button>
      <Button
        label={translate(Lingui.msgTag`Get help`)}
        size=#small
        variant=#outline
        color=#secondary
        onPress=onPressHelp
        style={Style.Object(dict{"backgroundColor": JsValue.toUnknown("transparent")})}
      >
        <Button.Text>{Lingui.trans(Lingui.msgTag`Help`)}</Button.Text>
      </Button>
    </NativeView>
  }

  let make = React.memo(make)
}

module Content = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    let insets = NativeSafeArea.useInsets()
    let setDrawerOpen = DrawerOpen.useSetDrawerOpen()
    let navigation = Navigation.useNavigation()
    let analytics = PostUi.useAnalytics()
    let {
      isAtHome,
      isAtSearch,
      isAtAtmosphere,
      isAtFeeds,
      isAtBookmarks,
      isAtNotifications,
      isAtMyProfile,
      isAtMessages,
    } = UseNavigationTabState.useNavigationTabState()
    let {hasSession, currentAccount} = SessionContexts.useSession()
    let inviteFriendsControl = Dialog.useDialogControl()
    let isAtmosphereEnabled = PostUi.enabled(
      PostUi.features(analytics),
      PostUi.atmosphereFlag(PostUi.features(analytics)),
    )
    let pressTab = React.useCallback4(
      (tab, surface) =>
        DrawerUi.pressTab(~navigation, ~setDrawerOpen, ~currentAccount, ~analytics, ~surface, tab),
      (navigation, setDrawerOpen, currentAccount, analytics),
    )
    let onPressHome = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => pressTab(#Home, #drawer),
      [pressTab],
    )
    let onPressSearch = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => pressTab(#Search, #drawer),
      [pressTab],
    )
    let onPressMessages = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => pressTab(#Messages, #drawer),
      [pressTab],
    )
    let onPressNotifications = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => pressTab(#Notifications, #drawer),
      [pressTab],
    )
    let onPressProfile = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => pressTab(#MyProfile, #drawer),
      [pressTab],
    )
    let onPressDrawerHeaderProfile = React.useCallback1(
      () => pressTab(#MyProfile, #drawerHeader),
      [pressTab],
    )
    let pressSecondary = React.useCallback3(tab => {
      PostUi.metricEvent(
        analytics,
        MetricEvent.navClick,
        {item: (DrawerUi.secondaryItem(tab) :> AppMetricPayloads.navItem), surface: #drawer},
      )
      DrawerUi.navigateSecondary(~navigation, ~setDrawerOpen, tab)
    }, (navigation, setDrawerOpen, analytics))
    let onPressMyFeeds = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => pressSecondary(#Feeds),
      [pressSecondary],
    )
    let onPressAtmosphere = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => pressSecondary(#Atmosphere),
      [pressSecondary],
    )
    let onPressLists = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => pressSecondary(#Lists),
      [pressSecondary],
    )
    let onPressBookmarks = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => pressSecondary(#Bookmarks),
      [pressSecondary],
    )
    let onPressSettings = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => pressSecondary(#Settings),
      [pressSecondary],
    )
    let onPressFeedback = React.useCallback1((_: NativeEvents.gestureResponderEvent) => {
      NativeApi.Linking.openURL(
        DrawerUi.feedbackUrl({
          email: currentAccount->Option.flatMap(account => account.email),
          handle: currentAccount->Option.map(account => account.handle),
        }),
      )->ignore
    }, [currentAccount])
    let onPressHelp = React.useCallback0((_: NativeEvents.gestureResponderEvent) =>
      NativeApi.Linking.openURL(SettingsRootUi.helpDeskUrl)->ignore
    )
    <NativeView
      testID="drawer"
      style={Style.Array([
        Ui.flex1,
        Ui.borderR,
        Style.Object(theme.atoms.bg),
        Style.Object(theme.atoms.border_contrast_low),
      ])}
    >
      <NativeControls.ScrollView
        style={Style.Array([Ui.flex1])}
        contentContainerStyle={Style.Array([
          Style.Object(
            dict{
              "paddingTop": JsValue.toUnknown(
                Math.max(insets.top + DrawerUi.paddingTopXl, DrawerUi.paddingTopXl),
              ),
            },
          ),
        ])}
      >
        <NativeView style={Style.Array([Ui.pxXl])}>
          {switch (hasSession, currentAccount) {
          | (true, Some(account)) =>
            <ProfileCard
              account
              onPressProfile=onPressDrawerHeaderProfile
              onPressShare=?{AppEnv.isNative
                ? Some(
                    () => {
                      PostUi.metricEvent(
                        analytics,
                        MetricEvent.inviteDialogOpen,
                        {logContext: #Drawer},
                      )
                      setDrawerOpen(false)
                      DialogTypes.openControl(inviteFriendsControl)
                    },
                  )
                : None}
            />
          | _ =>
            <NativeView style={Style.Array([Ui.prXl])}>
              <NavSignupCard />
            </NativeView>
          }}
          <OTAChannelNotice style={Style.Array([Ui.mtLg])} />
          <Divider style={Style.Array([Ui.mtXl, Ui.mbSm])} />
        </NativeView>
        {if hasSession {
          <>
            <SearchItem isActive=isAtSearch onPress=onPressSearch />
            <HomeItem isActive=isAtHome onPress=onPressHome />
            <ChatItem isActive=isAtMessages onPress=onPressMessages />
            <NotificationsItem isActive=isAtNotifications onPress=onPressNotifications />
            {isAtmosphereEnabled
              ? <AtmosphereItem isActive=isAtAtmosphere onPress=onPressAtmosphere />
              : ReactElements.falseNode}
            <FeedsItem isActive=isAtFeeds onPress=onPressMyFeeds />
            <ListsItem onPress=onPressLists />
            <BookmarksItem isActive=isAtBookmarks onPress=onPressBookmarks />
            <ProfileItem isActive=isAtMyProfile onPress=onPressProfile />
            <SettingsItem onPress=onPressSettings />
          </>
        } else {
          <>
            <HomeItem isActive=isAtHome onPress=onPressHome />
            <FeedsItem isActive=isAtFeeds onPress=onPressMyFeeds />
            <SearchItem isActive=isAtSearch onPress=onPressSearch />
          </>
        }}
        <NativeView style={Style.Array([Ui.pxXl])}>
          <Divider style={Style.Array([Ui.mbXl, Ui.mtSm])} />
          <ExtraLinks />
        </NativeView>
      </NativeControls.ScrollView>
      <Footer onPressFeedback onPressHelp />
      <InviteFriendsDialog control=inviteFriendsControl />
    </NativeView>
  }
}

let \"DrawerContent" = React.memo(Content.make)
let make = \"DrawerContent"
