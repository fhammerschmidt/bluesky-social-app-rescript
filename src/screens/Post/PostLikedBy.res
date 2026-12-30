type props = {route: {params: {name: string, rkey: string}}}

@react.componentWithProps
let make = ({route}: props) => {
  let {name, rkey} = route.params
  let uri =
    UrlHelpers.makeRecordUri(
      name,
      "app.bsky.feed.post",
      rkey,
    )->RescriptAtproto.AtUri.uriStringToString
  let post = PostQueries.usePostQuery(Some(uri))->ReactQuery.fullData
  UseSetPostTitle.useSetPostTitle(post->Option.map(PostModeration.author))
  <Layout.ScreenView>
    <LayoutHeader.OuterView>
      <LayoutHeader.BackButtonView />
      <LayoutHeader.ContentView>
        {switch post {
        | Some(post) =>
          <>
            <LayoutHeader.TitleTextView>
              {Lingui.trans(Lingui.msgTag`Liked By`)}
            </LayoutHeader.TitleTextView>
            <LayoutHeader.SubtitleTextView>
              {React.string(
                Lingui.pluralText(
                  RescriptAtproto.PostView.likeCount(post)->Nullable.toOption->Option.getOr(0.),
                  {
                    one: "# like",
                    other: "# likes",
                  },
                ),
              )}
            </LayoutHeader.SubtitleTextView>
          </>
        | None => ReactElements.falseNode
        }}
      </LayoutHeader.ContentView>
      <LayoutHeader.SlotView />
    </LayoutHeader.OuterView>
    <PostLikedByList uri />
  </Layout.ScreenView>
}

let \"PostLikedByScreen" = make
