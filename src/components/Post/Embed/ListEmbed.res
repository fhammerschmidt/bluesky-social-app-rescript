module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration

type embed = {view: RescriptAtproto.Graph.listView}
type props = {embed: embed}

let \"ListEmbed" = React.component(({embed}: props) => {
  let theme = RescriptUi.useTheme()
  <ListCard
    view=embed.view
    style={Style.Array([
      RescriptUi.border,
      Style.Object(theme.atoms.border_contrast_low),
      RescriptUi.pMd,
      RescriptUi.roundedSm,
    ])}
  />
})

let \"ModeratedListEmbed" = React.component(({embed}: props) => {
  let moderationOpts = PostUi.useModerationOpts()
  let moderation = React.useMemo2(
    () =>
      Bindings.JsValue.isTruthy(moderationOpts)
        ? Some(Profile.moderateUserListOptional(embed.view, moderationOpts))
        : None,
    (embed.view, moderationOpts),
  )
  <PostEmbedUi.ContentHider
    modui={moderation->Option.map(decision => decision->Profile.ui("contentList"))}
    childContainerStyle={Style.Array([RescriptUi.ptXs])}
  >
    {React.jsx(\"ListEmbed", {embed: embed})}
  </PostEmbedUi.ContentHider>
})
