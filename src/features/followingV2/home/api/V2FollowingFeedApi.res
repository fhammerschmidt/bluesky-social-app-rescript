module Types = FeedApiTypes
module Client = RescriptAtproto.Client

type params = {client: Client.t}

let make = ({client}: params): Types.timelineApi => {
  peekLatest: () => Types.peek(client, Types.timelinePeek, {limit: 1.0}),
  fetch: async ({cursor, ?since, limit}) => {
    let {?cursor, ?startCursor, feed}: Types.timelinePage = await client->Client.call(
      Types.timelineV2,
      {cursor, since, limit},
    )
    {?cursor, ?startCursor, feed}
  },
}

let \"FollowingFeedAPI" = make
