module Style = NativeStyle
type props = {topic: string, trending?: bool}

@get external postCount: RecentTopics.topic => option<float> = "postCount"
@get external rawTrending: props => Nullable.t<bool> = "trending"

let \"PostTopicCard" = React.component((props: props) => {
  let topic = props.topic
  let trending = switch rawTrending(props) {
  | Nullable.Undefined => Nullable.make(false)
  | value => value
  }
  let theme = RescriptUi.useTheme()
  let {translate, i18n} = Lingui.useLingui()
  let countLabel = switch RecentTopics.useRecentTopic(topic)->Option.flatMap(postCount) {
  | Some(count) =>
    Some(
      Lingui.pluralText(
        count,
        {one: "# post", other: `${TopicPickerUi.formatCount(i18n, count)} posts`},
      ),
    )
  | _ => None
  }
  let label = switch countLabel {
  | Some(countLabel) if JsValue.isTruthy(countLabel) =>
    translate(Lingui.msgTag`More in this topic: ${Lingui.Text(topic)}, ${Lingui.Text(countLabel)}`)
  | _ => translate(Lingui.msgTag`More in this topic: ${Lingui.Text(topic)}`)
  }
  <ThreadNavigationUi.TopicLink
    testID="postTopicCard"
    to={ThreadNavigationUi.makeTopicLink(topic)}
    label
    style={Style.Array([
      RescriptUi.gapMd,
      RescriptUi.mtMd,
      RescriptUi.pxMd,
      RescriptUi.pySm,
      RescriptUi.roundedMd,
      RescriptUi.border,
      Style.Object(theme.atoms.border_contrast_low),
    ])}
    hoverStyle={Style.Object(theme.atoms.bg_contrast_25)}
  >
    <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textXs, Style.Object(theme.atoms.text_contrast_medium)])}
      >
        {React.string(translate(Lingui.msgTag`More in this topic`))}
      </RescriptUi.Text>
      <NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
      >
        {JsValue.isTruthy(trending)
          ? React.jsx(
              SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded",
              dict{
                "aria-hidden": JsValue.toUnknown(true),
                "width": JsValue.toUnknown(15),
                "fill": JsValue.toUnknown(theme.palette.primary_500),
                "style": JsValue.toUnknown(RescriptUi.flexShrink0),
              },
            )
          : ReactElements.FalsyChild.make(JsValue.toUnknown(trending))}
        <RescriptUi.Text
          numberOfLines=1.0
          style={Style.Array([
            RescriptUi.flexShrink,
            RescriptUi.textMd,
            RescriptUi.fontSemiBold,
            JsValue.isTruthy(trending)
              ? Style.Object(dict{"color": JsValue.toUnknown(theme.palette.primary_500)})
              : switch trending {
                | Nullable.Null => Style.Null
                | _ => Style.False
                },
          ])}
        >
          {React.string(topic)}
        </RescriptUi.Text>
        {switch countLabel {
        | Some(countLabel) if JsValue.isTruthy(countLabel) =>
          <RescriptUi.Text
            numberOfLines=1.0
            style={Style.Array([RescriptUi.textSm, Style.Object(theme.atoms.text_contrast_medium)])}
          >
            {React.string(translate(Lingui.msgTag`· ${Lingui.Text(countLabel)}`))}
          </RescriptUi.Text>
        | Some(countLabel) => React.string(countLabel)
        | None => ReactElements.undefined
        }}
      </NativeView>
    </NativeView>
    {React.jsx(
      SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
      dict{
        "aria-hidden": JsValue.toUnknown(true),
        "size": JsValue.toUnknown("sm"),
        "fill": JsValue.toUnknown(RescriptUi.color(RescriptUi.textContrastLow(theme.atoms))),
      },
    )}
  </ThreadNavigationUi.TopicLink>
})

let make = \"PostTopicCard"
