module Types = FeedApiTypes
module Client = RescriptAtproto.Client

type params = {client: Client.t}

let make = (_: params): Types.api => {
  peekLatest: async () => Demo.\"DEMO_FEED".feed->Array.get(0),
  fetch: async _ => Demo.\"DEMO_FEED",
}

let \"DemoFeedAPI" = make
