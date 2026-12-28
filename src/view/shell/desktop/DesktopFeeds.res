module Ui = RescriptUi
module Style = NativeStyle

@get external sourceKind: FeedQueries.savedFeedSourceInfo => string = "type"
@get external sourceAvatar: FeedQueries.savedFeedSourceInfo => option<string> = "avatar"
type feedMetric = {feedUri: string, feedDescriptor: string}

@send
external feedClick: (PostUi.analytics, @as("desktopFeeds:feed:click") _, feedMetric) => unit =
  "metric"

let rowStyle = (theme: Ui.theme, current) => Style.Array([
  Ui.flexRow,
  Ui.alignCenter,
  Ui.gapSm,
  Ui.selfStart,
  Ui.roundedSm,
  Style.Object(
    dict{"paddingVertical": JsValue.toUnknown(6.), "paddingHorizontal": JsValue.toUnknown(8.)},
  ),
  current
    ? Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_50)})
    : Style.False,
])

let rowTextStyle = (theme: Ui.theme, current, hovered) => Style.Array([
  Ui.textMd,
  Ui.leadingSnug,
  if current {
    Style.Array([Style.Object(theme.atoms.text), Ui.fontSemiBold])
  } else if hovered {
    Style.Object(theme.atoms.text)
  } else {
    Style.Object(theme.atoms.text_contrast_medium)
  },
])

let squareStyle = style => Style.Array([
  Ui.alignCenter,
  Ui.justifyCenter,
  Ui.roundedXs,
  style,
  Style.Object(dict{"width": JsValue.toUnknown(20.), "height": JsValue.toUnknown(20.)}),
])

module FeedItem = {
  @react.component
  let make = (~feedInfo: FeedQueries.savedFeedSourceInfo, ~current, ~onPress) => {
    let theme = Ui.useTheme()
    let {translate, i18n} = Lingui.useLingui()
    let {state: hovered, onIn, onOut} = UseInteractionState.useInteractionState()
    let displayName = FeedNames.getLocalizedFeedName(feedInfo :> FeedNames.feedNameSource, i18n)
    <NativePressable.HoverLink
      accessibilityRole=#link
      accessibilityLabel=displayName
      accessibilityHint={translate(Lingui.msgTag`Opens ${Lingui.Text(displayName)} feed`)}
      onPress
      onHoverIn=onIn
      onHoverOut=onOut
      style={rowStyle(theme, current)}
    >
      {if feedInfo.feedDescriptor === "following" {
        <NativeView
          style={squareStyle(
            Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_500)}),
          )}
        >
          {React.jsx(
            SvgIconFilterTimeline.\"FilterTimeline_Stroke2_Corner0_Rounded",
            dict{
              "style": JsValue.toUnknown({"width": 14., "height": 14.}),
              "fill": JsValue.toUnknown(Ui.white(theme.palette)),
            },
          )}
        </NativeView>
      } else {
        <UserAvatar
          kind={sourceKind(feedInfo) === "list" ? #list : #algo}
          size=20.
          avatar=?{ReactElements.optionalNullProp(Nullable.fromOption(sourceAvatar(feedInfo)))}
          noBorder=true
        />
      }}
      <Typography style={rowTextStyle(theme, current, hovered)} numberOfLines=1.>
        {React.string(displayName)}
      </Typography>
    </NativePressable.HoverLink>
  }
}

type phase = Loading | Unavailable | Ready(array<FeedQueries.savedFeedSourceInfo>)

let phase = query =>
  if ReactQuery.fullLoadingObserved(query) {
    Loading
  } else {
    switch (ReactQuery.fullErrorObserved(query), ReactQuery.fullData(query)) {
    | (Nullable.Value(error), _) if JsValue.isTruthy(error) => Unavailable
    | (_, Some(feeds)) => Ready(feeds)
    | _ => Unavailable
    }
  }

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let pinned = FeedQueries.usePinnedFeedsInfos()
  let selectedFeed = SelectedFeed.useSelectedFeed()
  let setSelectedFeed = SelectedFeed.useSetSelectedFeed()
  let navigation = ReactNavigation.useNavigation()
  let route = ReactNavigation.useNavigationState(state =>
    switch state {
    | None => ReactNavigation.routeFromDefault({name: "Home", params: None})
    | Some(state) => NavigationRoutes.getCurrentRoute(Some(state))
    }
  )
  switch phase(pinned) {
  | Loading =>
    <NativeView style={Style.Array([Style.Object(dict{"gap": JsValue.toUnknown(10.)})])}>
      {React.array(
        Array.fromInitializer(~length=5, index =>
          <NativeView
            key={Int.toString(index)}
            style={Style.Array([
              Ui.roundedSm,
              Style.Object(theme.atoms.bg_contrast_25),
              Style.Object(
                dict{
                  "height": JsValue.toUnknown(16.),
                  "width": JsValue.toUnknown(mod(index, 2) === 0 ? "60%" : "80%"),
                },
              ),
            ])}
          />
        ),
      )}
    </NativeView>
  | Unavailable => React.null
  | Ready(feeds) =>
    <NativeView
      style={Style.Array([
        Ui.flex1,
        Ui.web(
          Style.Object(
            dict{
              "gap": JsValue.toUnknown(2.),
              "paddingTop": JsValue.toUnknown(2.),
              "overflowY": JsValue.toUnknown("auto"),
            },
          ),
        ),
      ])}
    >
      {React.array(
        feeds->Array.mapWithIndex((feedInfo, index) => {
          let feed = feedInfo.feedDescriptor
          let current =
            ReactNavigation.routeName(route) === "Home" &&
              switch Nullable.toOption(selectedFeed) {
              | Some(selected) if selected !== "" => feed === selected
              | _ => index === 0
              }
          <FeedItem
            key=feedInfo.uri
            feedInfo
            current
            onPress={() => {
              feedClick(analytics, {feedUri: feedInfo.uri, feedDescriptor: feed})
              setSelectedFeed(Nullable.make(feed))
              ReactNavigation.dispatch(
                navigation,
                NavigationActions.getHomeNavigationAction(
                  Some(ReactNavigation.getState(navigation)),
                  Some(#navigate),
                ),
              )
              if (
                ReactNavigation.routeName(route) === "Home" && selectedFeed === Nullable.make(feed)
              ) {
                Events.emitSoftReset()
              }
            }}
          />
        }),
      )}
      <Link.Render
        to={Link.Path("/feeds")}
        label={translate(Lingui.msgTag`More feeds`)}
        style={rowStyle(theme, ReactNavigation.routeName(route) === "Feeds")}
      >
        {ReactElements.RenderChild.renderer(({hovered}: Button.context) => {
          let active = ReactNavigation.routeName(route) === "Feeds"
          <>
            <NativeView
              style={squareStyle(
                active
                  ? Style.Object(
                      dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_100)},
                    )
                  : Style.Object(Ui.bgContrast50(theme.atoms)),
              )}
            >
              {React.jsx(
                SvgIconPlus.\"PlusSmall_Stroke2_Corner0_Rounded",
                dict{
                  "style": JsValue.toUnknown({"width": 16., "height": 16.}),
                  "fill": JsValue.toUnknown(
                    active || hovered
                      ? Ui.color(theme.atoms.text)
                      : Ui.color(theme.atoms.text_contrast_medium),
                  ),
                },
              )}
            </NativeView>
            <Typography style={rowTextStyle(theme, active, hovered)} numberOfLines=1.>
              {React.string(translate(Lingui.msgTag`More feeds`))}
            </Typography>
          </>
        })}
      </Link.Render>
    </NativeView>
  }
}

let \"DesktopFeeds" = make
