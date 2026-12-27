module Types = FeedApiTypes
module Client = RescriptAtproto.Client

type params = {client: Client.t, userInterests?: string}
type source = Following | Discover
@module("#/lib/constants") external defaultFeed: string => string = "PROD_DEFAULT_FEED"
let \"FALLBACK_MARKER_POST" = FeedMarker.make()

let make = ({client, ?userInterests}: params): Types.api => {
  let createDiscover = interests =>
    CustomFeedApi.make({
      client,
      feedParams: {feed: defaultFeed("whats-hot")},
      userInterests: ?interests,
    })
  let following = ref(FollowingFeedApi.make({client: client}))
  let discover = ref(createDiscover(None))
  let source = ref(Following)
  let reset = () => {
    following := FollowingFeedApi.make({client: client})
    discover := createDiscover(userInterests)
    source := Following
  }
  {
    peekLatest: JsPromise.assimilatedAsync(async () =>
      switch source.contents {
      | Following => following.contents.peekLatest()
      | Discover => discover.contents.peekLatest()
      }
    ),
    fetch: async ({cursor, limit}) => {
      if !JsValue.isTruthy(cursor) {
        reset()
      }
      let (cursor, returnCursor, posts) = switch source.contents {
      | Discover => (cursor, None, [])
      | Following =>
        let {cursor: ?next, feed} = await following.contents.fetch({cursor, limit})
        if JsValue.isTruthy(next) {
          (cursor, next, feed->Array.copy)
        } else {
          source := Discover
          (Some(""), next, feed->Array.concat([\"FALLBACK_MARKER_POST"]))
        }
      }
      switch source.contents {
      | Discover if !Types.dev =>
        let {cursor: ?next, feed} = await discover.contents.fetch({cursor, limit})
        {cursor: ?next, feed: posts->Array.concat(feed)}
      | _ => {cursor: ?returnCursor, feed: posts}
      }
    },
  }
}

let \"HomeFeedAPI" = make
