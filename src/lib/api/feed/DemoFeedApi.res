module Types = FeedApiTypes
module Client = RescriptAtproto.Client

type params = {client: Client.t}
@module("#/lib/demo") external demoFeed: Types.page = "DEMO_FEED"

let make = (_: params): Types.api => {
  peekLatest: async () => demoFeed.feed->Array.get(0),
  fetch: async _ => demoFeed,
}

let \"DemoFeedAPI" = make
