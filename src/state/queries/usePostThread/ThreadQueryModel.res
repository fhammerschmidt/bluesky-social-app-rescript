type apiValue
type apiItem = {uri: string, mutable depth: float, value: apiValue}
type postValue = {post: RescriptAtproto.PostView.t, moreReplies: Nullable.t<float>}

@module("#/lexicons") @scope(("app", "bsky", "unspecced", "defs"))
external postSchema: LexiconBindings.schema<postValue> = "threadItemPost"

@get external checkedPostValue: apiItem => postValue = "value"

type postData = {uri: string, authorHandle: string}

type rec metadata = {
  depth: float,
  mutable isLastChild: bool,
  mutable isLastSibling: bool,
  mutable isPartOfLastBranchFromDepth: Nullable.t<float>,
  mutable nextItemDepth: Nullable.t<float>,
  mutable parentMetadata: Nullable.t<metadata>,
  mutable prevItemDepth: Nullable.t<float>,
  mutable precedesChildReadMore: bool,
  mutable followsReadMoreUp: bool,
  postData: postData,
  mutable repliesCount: float,
  mutable repliesUnhydrated: float,
  mutable repliesSeenCounter: float,
  mutable replyIndex: float,
  mutable skippedIndentIndices: Set.t<float>,
  mutable upcomingParentReadMore?: metadata,
}

type postUi = {
  isAnchor: bool,
  showParentReplyLine: bool,
  showChildReplyLine: bool,
  indent: float,
  isLastChild: bool,
  skippedIndentIndices: Set.t<float>,
  precedesChildReadMore: bool,
}

type restrictedUi = {showChildReplyLine: bool, showParentReplyLine: bool}
