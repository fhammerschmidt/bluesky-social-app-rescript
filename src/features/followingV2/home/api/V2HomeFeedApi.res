module Types = FeedApiTypes
module Client = RescriptAtproto.Client

type params = {client: Client.t, userInterests?: string}
type source = [#discover]

type api = {
  peekLatest: option<{source?: source}> => promise<option<Types.item>>,
  fetch: Types.timelineFetchParams => promise<Types.timelinePage>,
}

@module("#/lib/constants") external defaultFeed: string => string = "PROD_DEFAULT_FEED"
let \"FALLBACK_MARKER_POST" = FeedMarker.make()

let make = ({client, ?userInterests}: params): api => {
  let following = V2FollowingFeedApi.make({client: client})
  let discover = CustomFeedApi.makeV2({
    client,
    feedParams: {feed: defaultFeed("whats-hot")},
    ?userInterests,
  })
  {
    peekLatest: JsPromise.assimilatedAsync(async options =>
      switch options {
      | Some({source: ?Some(#discover)}) => discover.peekLatest()
      | _ => following.peekLatest()
      }
    ),
    fetch: async ({cursor, ?since, ?source, limit}) =>
      switch source {
      | Some(#discover) =>
        let {?cursor, feed} = await discover.fetch({cursor, limit})
        {?cursor, source: #discover, feed}
      | None =>
        let res = await following.fetch({cursor, ?since, limit})
        if JsValue.isTruthy(res.cursor) || since !== None {
          res
        } else {
          let feed = res.feed->Array.concat([\"FALLBACK_MARKER_POST"])
          if Types.dev {
            {startCursor: ?res.startCursor, source: #discover, feed}
          } else {
            let discoverPage = await discover.fetch({cursor: Some(""), limit})
            {
              cursor: ?discoverPage.cursor,
              startCursor: ?res.startCursor,
              source: #discover,
              feed: feed->Array.concat(discoverPage.feed),
            }
          }
        }
      },
  }
}

let \"HomeFeedAPI" = make
