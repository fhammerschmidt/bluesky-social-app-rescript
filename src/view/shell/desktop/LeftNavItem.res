module Style = NativeStyle
module Ui = RescriptUi
module Navigation = ReactNavigation

@inline(never)
let unreadLabel = (translate, count) =>
  translate(
    Lingui.msg({
      message: Lingui.macroTemplate`${Lingui.Text(
        Lingui.pluralCount(
          Lingui.StringCount(count),
          {one: "# unread item", other: "# unread items"},
        ),
      )}`,
    }),
  )

@react.component
let make = (
  ~count=?,
  ~hasNew=?,
  ~href,
  ~minimal,
  ~navItem: LeftNavUi.navItem,
  ~onNavigateTab=?,
) => {
  let theme = Ui.useTheme()
  let {translate} = Lingui.useLingui()
  let label = LeftNavUi.label(translate, navItem)
  let beta = navItem === #atmosphere
  let exactMatch = beta
  let icons = LeftNavUi.icons(navItem)
  let accessLabel = beta
    ? translate(Lingui.msg({message: Lingui.macroTemplate`${Lingui.Text(label)}, Beta`}))
    : label
  let analytics = PostUi.useAnalytics()
  let {currentAccount} = SessionContexts.useSession()
  let pathName = React.useMemo1(() => {
    let (name, _) = Routes.router.matchPath(href)
    name
  }, [href])
  let navigationState = Navigation.useNavigationState(state => state)
  let currentRoute = NavigationRoutes.getCurrentRoute(navigationState)
  let tab = LeftNavUi.tab(navItem)
  let isCurrent = if navItem === #profile {
    LeftNavUi.isCurrentProfile(currentRoute, currentAccount)
  } else {
    NavigationRoutes.isTab(Navigation.routeName(currentRoute), pathName)
  }
  let isSelected = AppEnv.isNative
    ? NavigationRoutes.getTabState(navigationState, tab :> string) !== NavigationRoutes.Outside
    : isCurrent
  let isRelated = !exactMatch && String.startsWith(Navigation.routeName(currentRoute), pathName)
  let navigation = Navigation.useNavigation()
  let onPress = React.useCallback7(event => {
    PostUi.metricEvent(
      analytics,
      MetricEvent.navClick,
      {item: (navItem :> AppMetricPayloads.navItem), surface: #leftNav},
    )
    if !LeftNavUi.modifiedClick(event) {
      NativeEvents.preventGestureDefaultIfPresent(event)
      switch onNavigateTab {
      | Some(navigate) => navigate(tab)
      | None if isCurrent => Events.emitSoftReset()
      | None => LeftNavUi.navigatePath(navigation, href)
      }
    }
  }, (navigation, href, isCurrent, analytics, navItem, onNavigateTab, tab))
  let icon = isSelected || (!AppEnv.isNative && isRelated) ? icons.active : icons.inactive
  <PressableWithHover
    style={NativePressable.Array([
      Ui.flexRow,
      Ui.alignCenter,
      Ui.pMd,
      Ui.roundedFull,
      Ui.gapSm,
      Ui.outlineInset1,
      Ui.transitionColor,
    ])}
    hoverStyle={Style.Object(theme.atoms.bg_contrast_25)}
    onPress
    href
    dataSet={dict{"noUnderline": NativeView.Number(1.)}}
    role=#link
    accessibilityLabel=accessLabel
    accessibilityState=?{AppEnv.isNative ? Some({selected: isSelected}) : None}
    accessibilityHint=""
  >
    <NativeView
      style={Style.Array([
        Ui.alignCenter,
        Ui.justifyCenter,
        Style.Object(dict{"width": JsValue.toUnknown(24.), "height": JsValue.toUnknown(24.)}),
        Ui.z10,
      ])}
    >
      {React.jsx(
        icon,
        dict{
          "aria-hidden": JsValue.toUnknown(true),
          "width": JsValue.toUnknown(28.),
          "style": JsValue.toUnknown(theme.atoms.text),
        },
      )}
      {switch BottomBarUi.badge(count, hasNew) {
      | BottomBarUi.Count(count) =>
        <NativeView
          style={Style.Array([
            Ui.absolute,
            Ui.inset0,
            Style.Object(dict{"right": JsValue.toUnknown(-20.)}),
          ])}
        >
          <Typography
            accessibilityLabel={unreadLabel(translate, count)}
            accessibilityHint=""
            accessible=true
            numberOfLines=1.
            style={Style.Array([
              Ui.absolute,
              Ui.textXs,
              Ui.fontSemiBold,
              Ui.roundedFull,
              Ui.textCenter,
              Ui.leadingTight,
              Ui.z20,
              Style.Object(
                dict{
                  "top": JsValue.toUnknown("-10%"),
                  "left": JsValue.toUnknown(String.length(count) === 1 ? 12. : 8.),
                  "backgroundColor": JsValue.toUnknown(theme.palette.primary_500),
                  "color": JsValue.toUnknown(Ui.white(theme.palette)),
                  "lineHeight": JsValue.toUnknown(Ui.atomFontSize(Ui.textSm)),
                  "paddingHorizontal": JsValue.toUnknown(4.),
                  "paddingVertical": JsValue.toUnknown(1.),
                  "minWidth": JsValue.toUnknown(16.),
                },
              ),
            ])}
          >
            {React.string(count)}
          </Typography>
        </NativeView>
      | Dot =>
        <NativeView
          style={Style.Array([
            Ui.absolute,
            Ui.roundedFull,
            Ui.z20,
            Style.Object(
              dict{
                "backgroundColor": JsValue.toUnknown(theme.palette.primary_500),
                "width": JsValue.toUnknown(8.),
                "height": JsValue.toUnknown(8.),
                "right": JsValue.toUnknown(-2.),
                "top": JsValue.toUnknown(-4.),
              },
            ),
          ])}
        />
      | NoBadge => React.null
      }}
    </NativeView>
    {!minimal
      ? <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
          <Typography style={Style.Array([Ui.textXl, isSelected ? Ui.fontBold : Ui.fontNormal])}>
            {React.string(label)}
          </Typography>
          {beta ? <BetaTag /> : ReactElements.falseNode}
        </NativeView>
      : ReactElements.falseNode}
  </PressableWithHover>
}
