module Style = NativeStyle

type props = {post: RescriptAtproto.PostView.t}

// The expanded anchor's likes stat links to its list of likers.
let \"LikesStat" = React.component(({post}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let formatPostStatCount = PostControlUtils.useFormatPostStatCount()
  let analytics = PostUi.useAnalytics()
  let likeCount = post->RescriptAtproto.PostView.likeCount->Nullable.toOption->Option.getOr(0.0)
  if likeCount == 0.0 {
    React.null
  } else {
    let uri = RescriptAtproto.AtUri.make(RescriptAtproto.PostView.uri(post))
    let likesHref = PostUi.makeProfileLink(
      PostModeration.author(post),
      ["post", RescriptAtproto.AtUri.rkey(uri), "liked-by"],
    )
    <ThreadStatsUi.Link
      to=likesHref
      label={translate(Lingui.msgTag`Likes on this post`)}
      onPress={() =>
        PostUi.metricEvent(analytics, MetricEvent.postLikedByClick, {})->JsValue.toUnknown}
    >
      <RescriptUi.Text
        testID="likeCount-expanded"
        style={Style.Array([RescriptUi.textMd, Style.Object(theme.atoms.text_contrast_medium)])}
      >
        {Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroTemplate`<0>${Lingui.Text(
              formatPostStatCount(likeCount),
            )}</0> ${Lingui.Text(Lingui.pluralText(likeCount, {one: "like", other: "likes"}))}`,
            comment: "Like count display, the <0> tags enclose the number of likes in bold (will never be 0)",
          }),
          dict{
            "0": <RescriptUi.TextSlot
              style={Style.Array([
                RescriptUi.textMd,
                RescriptUi.fontSemiBold,
                Style.Object(theme.atoms.text),
              ])}
            />,
          },
        )}
      </RescriptUi.Text>
    </ThreadStatsUi.Link>
  }
})

let make = \"LikesStat"
