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

type t = {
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

type args = {
  feedTuners: array<FeedTuner.tunerFn>,
  moderationOpts: option<ProfileModeration.options>,
  ignoreFilterFor: option<string>,
  isDiscover: bool,
}

let toFeedPostSlice: (
  FeedSlice.t,
  option<ProfileModeration.options>,
  option<string>,
  bool,
) => option<t>

let sameArgs: (args, args) => bool
let assertModeration: (array<FeedApiTypes.item>, SdkModerationTypes.fullPrefs) => unit
