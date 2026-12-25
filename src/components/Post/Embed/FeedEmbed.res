module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module FeedView = RescriptAtproto.FeedView

type embed = {view: FeedView.t}
type props = {embed: embed}

let \"FeedEmbed" = React.component(({embed}: props) => {
  let theme = RescriptUi.useTheme()
  let view = embed.view
  React.jsx(
    FeedCard.\"Link",
    dict{
      "view": Bindings.JsValue.toUnknown(view),
      "style": Bindings.JsValue.toUnknown(
        Style.Array([
          RescriptUi.border,
          Style.Object(theme.atoms.border_contrast_low),
          RescriptUi.pSm,
          RescriptUi.roundedMd,
        ]),
      ),
      "children": Bindings.JsValue.toUnknown(
        <FeedCard.CardOuter>
          <FeedCard.CardHeader>
            <FeedCard.CardAvatar src={view->FeedView.avatar} size=48.0 />
            <FeedCard.Byline
              title={view->FeedView.displayName}
              creator={Nullable.make(Profile.feedCreatorProfile(view))}
              uri={view->FeedView.uri}
            />
          </FeedCard.CardHeader>
        </FeedCard.CardOuter>,
      ),
    },
  )
})

let \"ModeratedFeedEmbed" = React.component(({embed}: props) => {
  let moderationOpts = PostUi.useModerationOpts()
  let moderation = React.useMemo2(
    () =>
      Bindings.JsValue.isTruthy(moderationOpts)
        ? Some(Profile.moderateFeedGenerator(embed.view, moderationOpts))
        : None,
    (embed.view, moderationOpts),
  )
  <PostEmbedUi.ContentHider
    modui={moderation->Option.map(decision => decision->Profile.ui("contentList"))}
    childContainerStyle={Style.Array([RescriptUi.ptXs])}
  >
    {React.jsx(\"FeedEmbed", {embed: embed})}
  </PostEmbedUi.ContentHider>
})
