type item = {
  @as("_reactKey") reactKey: string,
  uri: string,
  post: RescriptAtproto.PostView.t,
  record: FeedSlice.postRecord,
  postNumbering: option<FeedSlice.numbering>,
  moderation: ProfileModeration.decision,
  parentAuthor: option<ProfileModeration.view>,
  isParentBlocked: bool,
  isParentNotFound: bool,
}

type slice = {
  @as("_reactKey") reactKey: string,
  @as("_isFeedPostSlice") isFeedPostSlice: bool,
  isIncompleteThread: bool,
  isFallbackMarker: bool,
  feedContext: option<string>,
  reqId: option<string>,
  reason: option<FeedApiTypes.reason>,
  feedPostUri: string,
  items: array<item>,
}
