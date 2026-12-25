module Lingui = Bindings.Lingui
type routeParams = {name: string, rkey: string}
type route = {params: routeParams}
type props = {route: route}

let \"CustomFeedLikedByScreen" = React.component(({route}: props) => {
  let {name, rkey} = route.params
  let uri =
    UrlHelpers.makeRecordUri(
      name,
      "app.bsky.feed.generator",
      rkey,
    )->RescriptAtproto.AtUri.uriStringToString
  <LayoutHeaderUi.Screen testID="customFeedLikedByScreen">
    <LayoutHeaderUi.Outer>
      <LayoutHeaderUi.BackButton />
      <LayoutHeaderUi.Content>
        <LayoutHeaderUi.TitleText>{Lingui.trans(Lingui.msgTag`Liked By`)}</LayoutHeaderUi.TitleText>
      </LayoutHeaderUi.Content>
      <LayoutHeaderUi.Slot />
    </LayoutHeaderUi.Outer>
    <CustomFeedUi.PostLikedBy uri />
  </LayoutHeaderUi.Screen>
})

let make = \"CustomFeedLikedByScreen"
