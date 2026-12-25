module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = HomeHeaderUi.layoutProps

let \"HomeHeaderLayoutDesktopAndTablet" = React.component((props: HomeHeaderUi.rawProps) => {
  let children = HomeHeaderUi.children(props)
  let anchor = HomeHeaderUi.tabBarAnchor(props)
  let theme = RescriptUi.useTheme()
  let {onLayout} = HomeHeaderUi.useShellHeaderLayout()
  let {hasSession} = BadgeUi.useSession()
  let {translate} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let logoVariant = HomeHeaderUi.useLogoVariant()
  let gutters = HomeHeaderUi.useGutters((0., #base))

  <>
    {hasSession
      ? <LayoutHeaderUi.Center>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              gutters,
              RescriptUi.ptMd,
              Style.Object(theme.atoms.bg),
            ])}
          >
            <Bindings.NativeView
              style={Style.Object(dict{"width": Bindings.JsValue.toUnknown(34)})}
            />
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.flex1,
                RescriptUi.alignCenter,
                RescriptUi.justifyCenter,
              ])}
            >
              <HomeHeaderUi.Logo width={logoVariant == "kawaii" ? 60. : 28.} />
            </Bindings.NativeView>
            <HomeHeaderUi.FeedLink
              to={Path("/feeds")}
              hitSlop={HomeHeaderUi.hitSlop10}
              label={translate(Lingui.msgTag`View your feeds and explore more`)}
              size=#small
              variant=#ghost
              color=#secondary
              shape=#square
              onPress={() => ax->HomeHeaderUi.navClick({"item": #feeds, "surface": #topBar})}
              style={Style.Array([RescriptUi.justifyCenter])}
            >
              <InterestTabsUi.ButtonIcon
                icon={SvgIconHashtag.\"Hashtag_Stroke2_Corner0_Rounded"} size=#lg
              />
            </HomeHeaderUi.FeedLink>
          </Bindings.NativeView>
        </LayoutHeaderUi.Center>
      : Bindings.ReactElements.falseNode}
    {switch anchor {
    | Nullable.Value(element) => element
    | Nullable.Null => React.null
    | Nullable.Undefined => Bindings.ReactElements.undefined
    }}
    <LayoutHeaderUi.Center
      style={Style.Array([
        RescriptUi.sticky,
        RescriptUi.z10,
        RescriptUi.alignCenter,
        Style.Object(theme.atoms.bg),
        Style.Object(dict{"top": Bindings.JsValue.toUnknown(0)}),
      ])}
      onLayout
    >
      {children}
    </LayoutHeaderUi.Center>
  </>
})

let \"HomeHeaderLayout" = React.component((props: props) => {
  let {gtMobile} = RescriptUi.useBreakpoints()
  let raw = Bindings.JsObject.omitOwnEnumerable(props, [])
  if gtMobile {
    React.jsx(\"HomeHeaderLayoutDesktopAndTablet", raw)
  } else {
    React.jsx(HomeHeaderUi.mobileRaw, raw)
  }
})

let make = \"HomeHeaderLayout"
