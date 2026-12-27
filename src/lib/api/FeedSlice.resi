type numbering = {opThreadPostIndex: float, opThreadPostCount: float}
type postRecord = RescriptAtproto.PostRecord.t<unknown>

type item = {
  post: RescriptAtproto.PostView.t,
  record: postRecord,
  postNumbering: option<numbering>,
  parentAuthor: option<ProfileModeration.view>,
  isParentBlocked: bool,
  mutable isParentNotFound: bool,
}

type authors = {
  author: ProfileModeration.view,
  parentAuthor: option<ProfileModeration.view>,
  grandparentAuthor: option<ProfileModeration.view>,
  rootAuthor: option<ProfileModeration.view>,
}

type t = {
  @as("_reactKey") reactKey: string,
  @as("_feedPost") feedPost: FeedApiTypes.item,
  items: array<item>,
  isIncompleteThread: bool,
  isFallbackMarker: bool,
  isOrphan: bool,
  isThreadMuted: bool,
  rootUri: string,
  feedPostUri: string,
}

let createSlices: array<FeedApiTypes.item> => array<t>
let isQuotePost: t => bool
let isReply: t => bool
let isRepost: t => bool
let reason: t => option<FeedApiTypes.reason>
let feedContext: t => option<string>
let reqId: t => option<string>
let likeCount: t => float
let containsUri: (t, string) => bool
let getAuthors: t => authors
