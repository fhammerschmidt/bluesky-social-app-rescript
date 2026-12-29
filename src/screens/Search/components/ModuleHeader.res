module U = ModuleHeaderUi
module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
module Feed = RescriptAtproto.FeedView
module V = JsValue
module O = JsObject

type containerProps = {style?: Style.t, children: React.element, bottomBorder?: bool}

let \"Container" = React.component((props: containerProps) => {
  let {?style, children, ?bottomBorder} = props
  let t = Ui.useTheme()
  let border = switch bottomBorder {
  | Some(true) => Style.Array([SearchResultsUi.borderB, Style.Object(t.atoms.border_contrast_low)])
  | Some(false) => Style.False
  | None => Style.Undefined
  }
  <View
    style={Style.Array([
      Ui.flexRow,
      Ui.alignCenter,
      TopicPickerUi.pxLg,
      U.pt2xl,
      Ui.pbMd,
      Ui.gapXs,
      Style.Object(t.atoms.bg),
      border,
      style->Option.getOr(Style.Undefined),
    ])}
  >
    {children}
  </View>
})

type linkProps = {feed: Feed.t, children?: React.element}

let \"FeedLink" = React.component((props: linkProps) => {
  let {feed, ?children} = props
  let t = Ui.useTheme()
  let uri = React.useMemo1(() => RescriptAtproto.AtUri.make(Feed.uri(feed)), [Feed.uri(feed)])
  <U.FeedLink
    to={U.makeCustomFeedLink(uri->RescriptAtproto.AtUri.host, uri->RescriptAtproto.AtUri.rkey)}
    label={Feed.displayName(feed)}
    style={Style.Array([Ui.flex1])}
  >
    {({focused, hovered, pressed}) =>
      <View
        style={Style.Array([
          Ui.flex1,
          Ui.flexRow,
          Ui.alignCenter,
          Style.Object(dict{"gap": V.toUnknown(10)}),
          Ui.roundedMd,
          U.pXs,
          Style.Object(dict{"marginLeft": V.toUnknown(-6)}),
          focused || hovered || pressed ? Style.Object(t.atoms.bg_contrast_25) : Style.False,
        ])}
      >
        {children->Option.getOr(React.null)}
      </View>}
  </U.FeedLink>
})

type feedProps = {feed: Feed.t}

let \"FeedAvatar" = React.component((props: feedProps) =>
  <U.Avatar kind=#algo size=38. avatar={Feed.avatar(props.feed)} />
)

type iconProps = {icon: TEMPLATE.icon, size?: U.size}

let \"Icon" = React.component((props: iconProps) => {
  let {icon, ?size} = props
  let t = Ui.useTheme()
  let iconSize = Common.sizes->Dict.getUnsafe(size->Option.getOr(#lg) :> string)
  <View
    style={Style.Array([
      Ui.z20,
      Style.Object(
        dict{
          "width": V.toUnknown(iconSize),
          "height": V.toUnknown(iconSize),
          "marginLeft": V.toUnknown(-2),
        },
      ),
    ])}
  >
    {React.jsx(
      icon,
      dict{"width": V.toUnknown(iconSize), "fill": V.toUnknown(t.atoms.text->Ui.color)},
    )}
  </View>
})

// Preserve the open Typography props, including own enumerable symbol keys.
let \"TitleText" = React.component((props: Ui.Text.props) => {
  let style = props.style->Option.getOr(Style.Undefined)
  let rest = O.omitOwnEnumerable(props, ["style"])
  React.jsx(
    U.rawText,
    dict{
      "style": V.toUnknown(Style.Array([Ui.fontSemiBold, Ui.flex1, U.textLg, style])),
      "emoji": V.toUnknown(true),
      ...rest,
    },
  )
})

let \"SubtitleText" = React.component((props: Ui.Text.props) => {
  let style = props.style->Option.getOr(Style.Undefined)
  let rest = O.omitOwnEnumerable(props, ["style"])
  let t = Ui.useTheme()
  React.jsx(
    U.rawText,
    dict{
      "style": V.toUnknown(
        Style.Array([
          Style.Object(t.atoms.text_contrast_medium),
          Ui.leadingTight,
          Ui.flex1,
          Ui.textSm,
          style,
        ]),
      ),
      ...rest,
    },
  )
})

type metricsTag = [#suggestedAccounts | #suggestedFeeds]
type searchButtonProps = {label: string, metricsTag: metricsTag, onPress: Nullable.t<unit => unit>}

let \"SearchButton" = React.component((props: searchButtonProps) => {
  let {label, metricsTag, onPress} = props
  let ax = PostUi.useAnalytics()
  <U.Button
    label
    size=#small
    variant=#ghost
    color=#secondary
    shape=#round
    pressableComponent={U.nativePressable(U.pressableScale)}
    onPress={Nullable.make(() => {
      ax->PostUi.metric("explore:module:searchButtonPress", dict{"module": V.toUnknown(metricsTag)})
      onPress->Nullable.toOption->Option.forEach(invoke => invoke())
    })}
    style={Style.Array([Style.Object(dict{"right": V.toUnknown(-4)})])}
  >
    <U.ButtonIcon
      icon={SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded"} size=#lg
    />
  </U.Button>
})

type ellipsisProps = {label: string, onPress: Nullable.t<unit => unit>}

let \"EllipsisButton" = React.component((props: ellipsisProps) =>
  <U.Button
    label=props.label
    size=#small
    variant=#ghost
    color=#secondary
    shape=#round
    pressableComponent={U.nativePressable(U.pressableScale)}
    onPress=props.onPress
    style={Style.Array([Style.Object(dict{"right": V.toUnknown(-4)})])}
  >
    <U.ButtonIcon icon={SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"} size=#md />
  </U.Button>
)

let \"PinButton" = React.component((props: feedProps) =>
  <View style={Style.Array([Ui.z20, Style.Object(dict{"marginRight": V.toUnknown(-6)})])}>
    <U.SaveButton
      pin=true view=props.feed size=#large color=#secondary variant=#ghost shape=#square text=false
    />
  </View>
)

module ContainerView = {
  let make = \"Container"
}

module IconView = {
  let make = \"Icon"
}

module Title = {
  let make = \"TitleText"
}

module Subtitle = {
  let make = \"SubtitleText"
}

module Search = {
  let make = \"SearchButton"
}

module Link = {
  let make = \"FeedLink"
}

module Avatar = {
  let make = \"FeedAvatar"
}

module Pin = {
  let make = \"PinButton"
}
