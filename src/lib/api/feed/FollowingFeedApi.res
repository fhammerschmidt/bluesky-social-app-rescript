module Types = FeedApiTypes
module Client = RescriptAtproto.Client

type params = {client: Client.t}

let make = ({client}: params): Types.api => {
  peekLatest: () => Types.peek(client, Types.timelinePeek, {limit: 1.0}),
  fetch: async ({cursor, limit}) => {
    let {?cursor, feed}: Types.timelinePage = await client->Client.call(
      Types.timeline,
      {cursor, limit},
    )
    {?cursor, feed}
  },
}

let \"FollowingFeedAPI" = make
