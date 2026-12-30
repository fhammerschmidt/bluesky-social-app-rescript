type props = {route: {params: {name: string, rkey: string}}}

@react.componentWithProps
let make = ({route: {params: {name, rkey}}}: props) => {
  let uri =
    UrlHelpers.makeRecordUri(
      name,
      "app.bsky.feed.post",
      rkey,
    )->RescriptAtproto.AtUri.uriStringToString
  <Layout.ScreenView testID="postThreadScreen">
    <PostThread uri />
  </Layout.ScreenView>
}

let \"PostThreadScreen" = make
