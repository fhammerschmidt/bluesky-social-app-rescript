module Types = FeedApiTypes
module Client = RescriptAtproto.Client

type params = {client: Client.t, feedParams: Types.listParams}

let make = ({client, feedParams}: params): Types.api => {
  peekLatest: () => Types.peek(client, Types.listFeed, Types.withLimit(feedParams, 1.0)),
  fetch: ({cursor, limit}) =>
    Types.fetch(client, Types.listFeed, Types.withPage(feedParams, cursor, limit)),
}

let \"ListFeedAPI" = make
