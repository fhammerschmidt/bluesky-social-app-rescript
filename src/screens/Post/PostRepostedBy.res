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
  PostThreadUi.useSetPostTitle(post->Option.map(PostModeration.author)->Nullable.fromOption)
  <Layout.ScreenView>
    <LayoutHeader.OuterView>
      <LayoutHeader.BackButtonView />
      <LayoutHeader.ContentView>
        {switch post {
        | Some(post) =>
          <>
            <LayoutHeader.TitleTextView>
              {Lingui.trans(Lingui.msgTag`Reposted By`)}
            </LayoutHeader.TitleTextView>
            <LayoutHeader.SubtitleTextView>
              {React.string(
                Lingui.pluralText(
                  RescriptAtproto.PostView.repostCount(post)->Nullable.toOption->Option.getOr(0.),
                  {
                    one: "# repost",
                    other: "# reposts",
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
    <PostRepostedByList uri />
  </Layout.ScreenView>
}

let \"PostRepostedByScreen" = make
