open ThreadQueryModel

type emptyUi = {}
type skeletonKind = [#anchor | #reply | #replyComposer]

// These constructors are the initial rows. The traversal fills in UI
// metadata on native objects after it determines branch boundaries.
@tag("type")
type row =
  | @as("threadPostNoUnauthenticated")
  Restricted({key: string, uri: string, depth: float, value: apiValue, ui: emptyUi})
  | @as("threadPostNotFound") NotFound({key: string, uri: string, depth: float, value: apiValue})
  | @as("threadPostBlocked") Blocked({key: string, uri: string, depth: float, value: apiValue})
  | @as("threadPost")
  Post({
      key: string,
      uri: string,
      depth: float,
      value: postValue,
      isBlurred: bool,
      moderation: ProfileModeration.decision,
      ui: emptyUi,
    })
  | @as("readMore")
  ReadMore({
      key: string,
      href: string,
      moreReplies: float,
      depth: float,
      skippedIndentIndices: Set.t<float>,
    })
  | @as("readMoreUp") ReadMoreUp({key: string, href: string})
  | @as("skeleton") Skeleton({key: string, item: skeletonKind})
  | @as("replyComposer") ReplyComposer({key: string})
  | @as("showOtherReplies") ShowOtherReplies({key: string, onPress: unit => unit})

type postInput = {
  uri: string,
  depth: float,
  value: postValue,
  moderationOpts: ProfileModeration.options,
  threadgateHiddenReplies: Set.t<string>,
}

type skeletonInput = {key: string, item: skeletonKind}
type placeholder = {@as("$type") tag: string, uri: string, depth: float, value: postValue}
type numbering = {opThreadPostIndex: float, opThreadPostCount: float}

let threadPostNoUnauthenticated: apiItem => row
let threadPostNotFound: apiItem => row
let threadPostBlocked: apiItem => row
let threadPost: postInput => row
let readMore: metadata => row
let readMoreUp: metadata => row
let skeleton: skeletonInput => row
let postViewToThreadPlaceholder: (RescriptAtproto.PostView.t, Nullable.t<numbering>) => placeholder
