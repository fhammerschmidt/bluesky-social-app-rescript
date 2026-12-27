type feedParams = {feed: string, limit?: float, cursor?: string}
type params = {client: RescriptAtproto.Client.t, feedParams: feedParams, userInterests?: string}
let make: params => FeedApiTypes.api
let makeV2: params => FeedApiTypes.api
let \"CustomFeedAPI": params => FeedApiTypes.api
let \"FollowingV2CustomFeedAPI": params => FeedApiTypes.api
