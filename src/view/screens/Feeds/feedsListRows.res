module Style = NativeStyle
module Lingui = Bindings.Lingui

type emptyProps = {}
type savedProps = {savedFeed: FeedQueries.savedFeedItem}
type interaction = {hovered: Nullable.t<bool>, pressed: Nullable.t<bool>}
@get external observedHovered: interaction => Nullable.t<bool> = "hovered"
@get external observedPressed: interaction => Nullable.t<bool> = "pressed"
@module("#/env") external isWeb: bool = "IS_WEB"
@get external generatorView: FeedQueries.savedFeedItem => RescriptAtproto.FeedView.t = "view"
@get external listView: FeedQueries.savedFeedItem => RescriptAtproto.Graph.listView = "view"

let \"FollowingFeed" = React.component((_: emptyProps) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  <NativeView
    style={Style.Array([
      RescriptUi.flex1,
      RescriptUi.pxLg,
      RescriptUi.pyMd,
      RescriptUi.borderB,
      Style.Object(theme.atoms.border_contrast_low),
    ])}
  >
    <FeedCard.CardHeader>
      <NativeView
        style={Style.Array([
          RescriptUi.alignCenter,
          RescriptUi.justifyCenter,
          Style.Object(
            dict{
              "width": JsValue.toUnknown(28),
              "height": JsValue.toUnknown(28),
              "borderRadius": JsValue.toUnknown(3),
              "backgroundColor": JsValue.toUnknown(theme.palette.primary_500),
            },
          ),
        ])}
      >
        {React.jsx(
          SvgIconFilterTimeline.\"FilterTimeline_Stroke2_Corner0_Rounded",
          dict{
            "style": JsValue.toUnknown(
              Style.Array([
                Style.Object(
                  dict{
                    "width": JsValue.toUnknown(18),
                    "height": JsValue.toUnknown(18),
                  },
                ),
              ]),
            ),
            "fill": JsValue.toUnknown(theme.palette->RescriptUi.white),
          },
        )}
      </NativeView>
      <FeedCard.Byline
        title={translate(Lingui.msg({message: "Following", context: "feed-name"}))}
      />
    </FeedCard.CardHeader>
  </NativeView>
})

let \"SavedFeed" = React.component(({savedFeed}: savedProps) => {
  let theme = RescriptUi.useTheme()
  let {i18n} = Lingui.useLingui()
  let commonStyle = Style.Array([
    RescriptUi.wFull,
    RescriptUi.flex1,
    RescriptUi.pxLg,
    RescriptUi.pyMd,
    RescriptUi.borderB,
    Style.Object(theme.atoms.border_contrast_low),
  ])
  let rowStyle = interaction => {
    let hovered = observedHovered(interaction)
    let pressed = observedPressed(interaction)
    let overlay = if JsValue.isTruthy(hovered) || JsValue.isTruthy(pressed) {
      Style.Object(theme.atoms.bg_contrast_25)
    } else {
      switch pressed {
      | Nullable.Null => Style.Null
      | Undefined => Style.Undefined
      | Value(_) => Style.False
      }
    }
    Style.Array([commonStyle, overlay])
  }
  let chevron = () =>
    React.jsx(
      SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
      dict{
        "size": JsValue.toUnknown("sm"),
        "fill": JsValue.toUnknown(theme.atoms->RescriptUi.textContrastLow->RescriptUi.color),
      },
    )
  switch savedFeed {
  | FeedQueries.Feed(_) =>
    let testID = `saved-feed-${RescriptAtproto.FeedView.displayName(generatorView(savedFeed))}`
    let raw = JsObject.omitOwnEnumerable(savedFeed, [])
    React.jsx(
      FeedCard.\"Link",
      dict{
        "testID": JsValue.toUnknown(testID),
        ...raw,
        "children": JsValue.toUnknown((interaction: interaction) =>
          <NativeView style={rowStyle(interaction)}>
            <FeedCard.CardHeader>
              <FeedCard.CardAvatar
                src={RescriptAtproto.FeedView.avatar(generatorView(savedFeed))} size=28.
              />
              <FeedCard.Byline
                title={FeedNames.getLocalizedFeedViewName(generatorView(savedFeed), i18n)}
              />
              {chevron()}
            </FeedCard.CardHeader>
          </NativeView>
        ),
      },
    )
  | List(_) =>
    let testID = `saved-feed-${RescriptAtproto.Graph.listName(listView(savedFeed))}`
    let raw = JsObject.omitOwnEnumerable(savedFeed, [])
    React.jsx(
      ListCard.\"Link",
      dict{
        "testID": JsValue.toUnknown(testID),
        ...raw,
        "children": JsValue.toUnknown((interaction: interaction) =>
          <NativeView style={rowStyle(interaction)}>
            <FeedCard.CardHeader>
              <FeedCard.CardAvatar
                src={RescriptAtproto.Graph.listAvatar(listView(savedFeed))} size=28.
              />
              <ListCard.Byline title={RescriptAtproto.Graph.listName(listView(savedFeed))} />
              {chevron()}
            </FeedCard.CardHeader>
          </NativeView>
        ),
      },
    )
  | Timeline(_) => React.null
  }
})

let \"FeedOrFollowing" = React.component(({savedFeed}: savedProps) =>
  switch savedFeed {
  | FeedQueries.Timeline(_) => React.jsx(\"FollowingFeed", {})
  | _ => React.jsx(\"SavedFeed", {savedFeed: savedFeed})
  }
)

let \"SavedFeedPlaceholder" = React.component((_: emptyProps) => {
  let theme = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      RescriptUi.flex1,
      RescriptUi.pxLg,
      RescriptUi.pyMd,
      RescriptUi.borderB,
      Style.Object(theme.atoms.border_contrast_low),
    ])}
  >
    <FeedCard.CardHeader>
      {React.jsx(FeedCard.\"AvatarPlaceholder", {size: 28.})}
      {React.jsx(FeedCard.\"TitleAndBylinePlaceholder", {})}
    </FeedCard.CardHeader>
  </NativeView>
})

let \"FeedsSavedHeader" = React.component((_: emptyProps) => {
  let theme = RescriptUi.useTheme()
  let style = if isWeb {
    Style.Array([
      RescriptUi.flexRow,
      RescriptUi.pxMd,
      RescriptUi.pyLg,
      RescriptUi.gapMd,
      RescriptUi.borderB,
      Style.Object(theme.atoms.border_contrast_low),
    ])
  } else {
    Style.Array([
      Style.Object(dict{"flexDirection": JsValue.toUnknown("row-reverse")}),
      RescriptUi.pLg,
      RescriptUi.gapMd,
      RescriptUi.borderB,
      Style.Object(theme.atoms.border_contrast_low),
    ])
  }
  <NativeView style>
    <IconCircle icon=SvgIconListSparkle.\"ListSparkle_Stroke2_Corner0_Rounded" size=#lg />
    <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs])}>
      <RescriptUi.LegacyText
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.text2xl,
          RescriptUi.fontBold,
          Style.Object(theme.atoms.text),
        ])}
      >
        {Lingui.trans(Lingui.msgTag`My Feeds`)}
      </RescriptUi.LegacyText>
      <RescriptUi.LegacyText style={Style.Array([Style.Object(theme.atoms.text_contrast_high)])}>
        {Lingui.trans(Lingui.msgTag`All the feeds you've saved, right in one place.`)}
      </RescriptUi.LegacyText>
    </NativeView>
  </NativeView>
})

let \"FeedsAboutHeader" = React.component((_: emptyProps) => {
  let theme = RescriptUi.useTheme()
  let style = if isWeb {
    Style.Array([
      RescriptUi.flexRow,
      RescriptUi.pxMd,
      RescriptUi.ptLg,
      RescriptUi.pbLg,
      RescriptUi.gapMd,
    ])
  } else {
    Style.Array([
      Style.Object(dict{"flexDirection": JsValue.toUnknown("row-reverse")}),
      RescriptUi.pLg,
      RescriptUi.gapMd,
    ])
  }
  <NativeView style>
    <IconCircle
      icon=SvgIconListMagnifyingGlass.\"ListMagnifyingGlass_Stroke2_Corner0_Rounded" size=#lg
    />
    <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapSm])}>
      <RescriptUi.LegacyText
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.text2xl,
          RescriptUi.fontBold,
          Style.Object(theme.atoms.text),
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Discover New Feeds`)}
      </RescriptUi.LegacyText>
      <RescriptUi.LegacyText style={Style.Array([Style.Object(theme.atoms.text_contrast_high)])}>
        {Lingui.trans(
          Lingui.msgTag`Choose your own timeline! Feeds built by the community help you find content you love.`,
        )}
      </RescriptUi.LegacyText>
    </NativeView>
  </NativeView>
})

module OrFollowing = {
  let make = \"FeedOrFollowing"
}

module Placeholder = {
  let make = \"SavedFeedPlaceholder"
}

module SavedHeader = {
  let make = \"FeedsSavedHeader"
}

module AboutHeader = {
  let make = \"FeedsAboutHeader"
}
