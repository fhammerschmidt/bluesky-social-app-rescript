module Style = NativeStyle

module Prompt = {
  module Outer = {
    type props = {control: BadgeUi.dialogControl, testID?: string, children: React.element}
    @module("#/components/Prompt") external make: React.component<props> = "Outer"
  }

  type childrenProps = {children: React.element}

  module Content = {
    @module("#/components/Prompt") external make: React.component<childrenProps> = "Content"
  }

  module TitleText = {
    @module("#/components/Prompt") external make: React.component<childrenProps> = "TitleText"
  }

  module DescriptionText = {
    @module("#/components/Prompt") external make: React.component<childrenProps> = "DescriptionText"
  }

  module Actions = {
    @module("#/components/Prompt") external make: React.component<childrenProps> = "Actions"
  }

  module Action = {
    type props = {cta: string, color: [#secondary], onPress: unit => unit}
    @module("#/components/Prompt") external make: React.component<props> = "Action"
  }

  module Cancel = {
    type props = {cta: string}
    @module("#/components/Prompt") external make: React.component<props> = "Cancel"
  }
}

type promptProps = {control: BadgeUi.dialogControl, onConfirm: unit => unit}

@react.componentWithProps
let \"TrendingTopicsPrompt" = ({control, onConfirm}: promptProps) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  <Prompt.Outer control testID="trendingTopicsPrompt">
    <Prompt.Content>
      <Prompt.TitleText>{Lingui.trans(Lingui.msgTag`Trending topics`)}</Prompt.TitleText>
      <Prompt.DescriptionText>
        {Lingui.trans(
          Lingui.msgTag`Trending topics are based on what people are talking about on the network. Topic titles and descriptions are generated with AI.`,
        )}
      </Prompt.DescriptionText>
    </Prompt.Content>
    <Prompt.Actions>
      <Prompt.Action
        cta={translate(Lingui.msgTag`Hide trending topics`)} color=#secondary onPress=onConfirm
      />
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textSm,
          AppEnv.isWeb ? RescriptUi.textLeft : RescriptUi.textCenter,
          Style.Object(theme.atoms.text_contrast_medium),
          RescriptUi.pyXs,
        ])}
      >
        {Lingui.trans(Lingui.msgTag`You can update this later from your settings.`)}
      </RescriptUi.Text>
      <Prompt.Cancel cta={translate(Lingui.msgTag`Close`)} />
    </Prompt.Actions>
  </Prompt.Outer>
}

type metricContext = [#sidebar | #interstitial | #explore]

let useTrendingTopicSeen = (
  context: metricContext,
  feedUri: option<string>,
  rank: float,
  recId: option<string>,
  feedSliceIndex: option<float>,
) => {
  let analytics = PostUi.useAnalytics()
  let trackSeen = Once.useCallOnce(
    Some(
      () =>
        PostUi.metric(
          analytics,
          "trendingTopic:seen",
          dict{
            "context": JsValue.toUnknown(context),
            "feedUri": JsValue.toUnknown(feedUri),
            "rank": JsValue.toUnknown(rank),
            "feedSliceIndex": JsValue.toUnknown(feedSliceIndex),
            "recId": JsValue.toUnknown(recId),
          },
        ),
    ),
  )
  React.useEffect1(() => {
    trackSeen(None)
    None
  }, [trackSeen])
}

type linkOnly = {link: string}
let feedPath = /^\/profile\/([^/]+)\/feed\/([^/?#]+)/

let getTrendingTopicFeedUri = ({link}: linkOnly) => {
  let? Some(matches) = RegExp.exec(feedPath, link)
  let? Some(actor) = matches->Array.getUnsafe(1)
  let? Some(rkey) = matches->Array.getUnsafe(2)
  Some(
    UrlHelpers.makeRecordUri(
      decodeURIComponent(actor),
      "app.bsky.feed.generator",
      decodeURIComponent(rkey),
    )->RescriptAtproto.AtUri.uriStringToString,
  )
}

@tag("type")
type parsed =
  | @as("topic") Topic({label: string, displayName: string, uri: unit, url: string})
  | @as("tag") Tag({label: string, displayName: string, uri: unit, url: string})
  | @as("starter-pack") StarterPack({label: string, displayName: string, uri: unit, url: string})
  | @as("unknown") Unknown({label: string, displayName: string, uri: unit, url: string})

let useTopic = raw => {
  let {translate} = Lingui.useLingui()
  React.useMemo2(() => {
    let displayName = TrendView.topic(raw)
    let link = raw.TrendView.link
    if link->String.startsWith("/search") {
      Topic({
        label: translate(Lingui.msgTag`Browse posts about ${Lingui.Text(displayName)}`),
        displayName,
        uri: (),
        url: link,
      })
    } else if link->String.startsWith("/hashtag") {
      Tag({
        label: translate(Lingui.msgTag`Browse posts tagged with ${Lingui.Text(displayName)}`),
        displayName,
        uri: (),
        url: link,
      })
    } else if link->String.startsWith("/starter-pack") {
      StarterPack({
        label: translate(Lingui.msgTag`Browse Starter Pack ${Lingui.Text(displayName)}`),
        displayName,
        uri: (),
        url: link,
      })
    } else {
      Unknown({
        label: translate(Lingui.msgTag`Browse topic ${Lingui.Text(displayName)}`),
        displayName,
        uri: (),
        url: link,
      })
    }
  }, (translate, raw))
}

type linkProps = {
  topic: TrendView.t,
  metricContext: metricContext,
  rank: float,
  recId?: string,
  children?: ReactElements.RenderChild.t<RescriptUi.interaction>,
  onPress?: unit => unit,
}

@react.componentWithProps
let \"TrendingTopicLink" = (props: linkProps) => {
  let {topic: raw, metricContext, rank, ?recId, ?children} = props
  let rest = FormControlProps.omit(props, ["topic", "metricContext", "rank", "recId", "children"])
  let topic = useTopic(raw)
  let feedUri = getTrendingTopicFeedUri(raw :> linkOnly)
  useTrendingTopicSeen(metricContext, feedUri, rank, recId, None)
  let (label, url) = switch topic {
  | Topic({label, url}) | Tag({label, url}) | StarterPack({label, url}) | Unknown({label, url}) => (
      label,
      url,
    )
  }
  let initial = dict{
    "label": JsValue.toUnknown(label),
    "to": JsValue.toUnknown(url),
    "PressableComponent": JsValue.toUnknown(RescriptUi.nativePressable(RescriptUi.pressableScale)),
  }
  React.jsx(
    RescriptUi.rawLink,
    FormControlProps.merge(initial, rest, dict{"children": JsValue.toUnknown(children)}),
  )
}
