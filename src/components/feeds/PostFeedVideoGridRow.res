module Style = NativeStyle
module Post = RescriptAtproto.PostView

@unboxed type gutter = Pixels(float) | @as("base") Base
@module("#/alf") external useGutters: array<gutter> => Style.t = "useGutters"

module VideoCard = {
  type props = {
    post: Post.t,
    moderation: ProfileModeration.decision,
    sourceContext: VideoFeedSource.t,
    onInteract?: unit => unit,
  }

  @module("#/components/VideoPostCard") external make: React.component<props> = "VideoPostCard"
}

module Placeholder = {
  type props = {}

  @module("#/components/VideoPostCard")
  external make: React.component<props> = "VideoPostCardPlaceholder"
}

let useVideoGridColumns = () => RescriptUi.useBreakpoints().gtMobile ? 3 : 2

type props = {items: array<FeedPostTypes.item>, sourceContext: VideoFeedSource.t}

@react.componentWithProps
let make = ({items, sourceContext}: props) => {
  let analytics = PostUi.useAnalytics()
  let columns = useVideoGridColumns()
  let gutters = useGutters([Base, Base, Pixels(0.), Base])
  let posts =
    items->Array.filter(item =>
      LexiconBindings.isType(LexiconBindings.videoView, Post.embed(item.post))
    )
  if posts->Array.length !== items->Array.length {
    React.null
  } else {
    <NativeView style={Style.Array([gutters])}>
      <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm])}>
        <Grid.Row gap={RescriptUi.gap(RescriptUi.gapSm)}>
          {posts
          ->Array.map(item =>
            <Grid.Col key={Post.uri(item.post)} width={1. / Int.toFloat(columns)}>
              <VideoCard
                post=item.post
                sourceContext
                moderation=item.moderation
                onInteract={() =>
                  PostUi.metric(
                    analytics,
                    "videoCard:click",
                    dict{"context": JsValue.toUnknown("feed")},
                  )}
              />
            </Grid.Col>
          )
          ->React.array}
        </Grid.Row>
      </NativeView>
    </NativeView>
  }
}

let \"PostFeedVideoGridRow" = make

module RowPlaceholder = {
  @react.component
  let make = () => {
    let columns = useVideoGridColumns()
    let gutters = useGutters([Base, Base, Pixels(0.), Base])
    <NativeView style={Style.Array([gutters])}>
      <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm])}>
        {Array.make(~length=columns, 0)
        ->Array.mapWithIndex((_, index) => <Placeholder key={Int.toString(index)} />)
        ->React.array}
      </NativeView>
    </NativeView>
  }
}

let \"PostFeedVideoGridRowPlaceholder" = RowPlaceholder.make
