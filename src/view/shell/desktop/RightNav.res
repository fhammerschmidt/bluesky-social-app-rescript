module Ui = RescriptUi
module Style = NativeStyle

module LanguageDropdown = {
  @module("#/components/AppLanguageDropdown")
  external make: React.component<SettingsScreenUi.emptyProps> = "AppLanguageDropdown"
}

let useWebQueryParams = () => {
  let navigation = ReactNavigation.useNavigation()
  let (params, setParams) = React.useState(() => Some(dict{}))
  React.useEffect2(() => Some(
    ReactNavigation.addStateListener(navigation, event => {
      try {
        let routes = ReactNavigation.stateRoutes(event.data.state)
        let last = Array.getUnsafe(routes, Array.length(routes) - 1)
        let params = ReactNavigation.routeParams(last)
        setParams(_ => params)
      } catch {
      | _ => ()
      }
    }),
  ), (navigation, setParams))
  params
}

@react.component
let make = (~routeName, ~routeParams: option<AppQrUrls.params>=?) => {
  let theme = Ui.useTheme()
  let {translate} = Lingui.useLingui()
  let {hasSession, currentAccount} = SessionContexts.useSession()
  let logoVariant = HomeHeaderUi.useLogoVariant()
  let gutters = Ui.useSidebarGutters((#base, 0., #base, #wide))
  let isSearchScreen = routeName === "Search"
  let isMessagesRelatedScreen = String.startsWith(routeName, "Messages")
  let queryParams = useWebQueryParams()
  let showExploreScreenDuplicatedContent =
    !isSearchScreen ||
    queryParams
    ->Option.flatMap(params => Dict.get(params, "q"))
    ->Option.mapOr(false, JsValue.isTruthy)
  let {rightNavVisible, centerColumnOffset, leftNavMinimal} = Breakpoints.useLayoutBreakpoints()
  let {width: windowWidth} = NativeDimensions.useWindowDimensions()
  let (height, setHeight) = ReactState.useFloatState(0.)
  // Preserve the original compiled static search child through sidebar-only state updates.
  let search = React.useMemo0(() => <DesktopSearch />)
  if !rightNavVisible || isMessagesRelatedScreen {
    React.null
  } else {
    let width = centerColumnOffset ? 250. : 300.
    let translateX = 300. + (centerColumnOffset ? LayoutConstants.centerColumnOffset : 0.)
    let outerWidth = width + Ui.paddingLeft(gutters) + 2.
    // The fixed QR card must fit below overlapped sidebar content.
    let right = windowWidth / 2. + translateX + outerWidth
    let qrCardOverlaps =
      windowWidth - AppQrCard.\"APP_QR_CARD_MARGIN" - AppQrCard.\"APP_QR_CARD_WIDTH" < right
    let linkStyle = Style.Array([Style.Object(theme.atoms.text_contrast_medium)])
    let lowContrast = Style.Array([Style.Object(Ui.textContrastLow(theme.atoms))])
    <NativeView.DetailedStyledLayout
      onLayout={event => setHeight(event.nativeEvent.layout.height)}
      style={Style.Array([
        gutters,
        Ui.gapLg,
        Ui.pr2xs,
        Ui.web(
          Style.Object(
            dict{
              "position": JsValue.toUnknown("fixed"),
              "left": JsValue.toUnknown("50%"),
              "transform": JsValue.toUnknown(
                Array.concat(
                  [dict{"translateX": JsValue.toUnknown(translateX)}],
                  Ui.scrollbarOffsetTransforms,
                ),
              ),
              "width": JsValue.toUnknown(outerWidth),
              "maxHeight": JsValue.toUnknown("100vh"),
            },
          ),
        ),
      ])}
    >
      {!isSearchScreen ? search : ReactElements.falseNode}
      {hasSession
        ? <>
            <DesktopFeeds />
            <ProgressGuideList />
          </>
        : ReactElements.falseNode}
      {showExploreScreenDuplicatedContent
        ? <SidebarLiveEventFeedsBanner />
        : ReactElements.falseNode}
      {showExploreScreenDuplicatedContent ? <SidebarTrendingTopics /> : ReactElements.falseNode}
      <Typography
        style={Style.Array([Ui.leadingSnug, Style.Object(Ui.textContrastLow(theme.atoms))])}
      >
        {hasSession
          ? <>
              <Link.InlineText
                to={Link.Path(
                  DrawerUi.feedbackUrl({
                    email: currentAccount->Option.flatMap(account => account.email),
                    handle: currentAccount->Option.map(account => account.handle),
                  }),
                )}
                style=linkStyle
                label={translate(Lingui.msgTag`Feedback`)}
              >
                {React.string(translate(Lingui.msgTag`Feedback`))}
              </Link.InlineText>
              <Typography style=lowContrast>{React.string(" ∙ ")}</Typography>
            </>
          : ReactElements.falseNode}
        <Link.InlineText
          to={Link.Path("https://bsky.social/about/support/privacy-policy")}
          style=linkStyle
          label={translate(Lingui.msgTag`Privacy`)}
        >
          {React.string(translate(Lingui.msgTag`Privacy`))}
        </Link.InlineText>
        <Typography style=lowContrast>{React.string(" ∙ ")}</Typography>
        <Link.InlineText
          to={Link.Path("https://bsky.social/about/support/tos")}
          style=linkStyle
          label={translate(Lingui.msgTag`Terms`)}
        >
          {React.string(translate(Lingui.msgTag`Terms`))}
        </Link.InlineText>
        <Typography style=lowContrast>{React.string(" ∙ ")}</Typography>
        <Link.InlineText
          to={Link.Path(SettingsRootUi.helpDeskUrl)}
          style=linkStyle
          label={translate(Lingui.msgTag`Help`)}
        >
          {React.string(translate(Lingui.msgTag`Help`))}
        </Link.InlineText>
      </Typography>
      {logoVariant === "kawaii"
        ? <Typography
            style={Style.Array([
              Style.Object(theme.atoms.text_contrast_medium),
              Style.Object(dict{"marginTop": JsValue.toUnknown(12.)}),
            ])}
          >
            {Lingui.transWithComponents(
              Lingui.msg({message: "Logo by <0>@sawaratsuki.bsky.social</0>"}),
              dict{
                "0": <Link.InlineText
                  label={translate(Lingui.msgTag`Logo by @sawaratsuki.bsky.social`)}
                  to={Link.Path("/profile/sawaratsuki.bsky.social")}
                >
                  {React.null}
                </Link.InlineText>,
              },
            )}
          </Typography>
        : ReactElements.falseNode}
      {!hasSession && leftNavMinimal
        ? <NativeView
            style={Style.Array([Ui.wFull, Style.Object(dict{"height": JsValue.toUnknown(32.)})])}
          >
            <LanguageDropdown />
          </NativeView>
        : ReactElements.falseNode}
      <PortalUi.Portal>
        <AppQrCard
          routeName
          routeParams=?routeParams
          avoidTop={qrCardOverlaps ? height - Ui.paddingBottom(gutters) : 0.}
          aboveBottomBar=leftNavMinimal
        />
      </PortalUi.Portal>
    </NativeView.DetailedStyledLayout>
  }
}

let \"DesktopRightNav" = make
