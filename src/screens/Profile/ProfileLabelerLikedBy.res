module Lingui = Bindings.Lingui

let \"ProfileLabelerLikedByScreen" = React.component(({route}: ProfileScreenUi.props) => {
  let uri = UrlHelpers.makeRecordUri(route.params.name, "app.bsky.labeler.service", "self")
  let l = Lingui.useLingui().translate
  <LayoutHeaderUi.Screen>
    <ViewHeader title={l(Lingui.msgTag`Liked By`)} />
    <ProfileScreenUi.LikedByList uri />
  </LayoutHeaderUi.Screen>
})
