module Types = FeedApiTypes
module Client = RescriptAtproto.Client

type params = {client: Client.t, feedParams: Types.actorParams}

let make = ({client, feedParams}: params): Types.api => {
  peekLatest: () => Types.peek(client, Types.actorLikes, Types.withLimit(feedParams, 1.0)),
  fetch: ({cursor, limit}) =>
    Types.fetch(client, Types.actorLikes, Types.withPage(feedParams, cursor, limit)),
}

let \"LikesFeedAPI" = make
