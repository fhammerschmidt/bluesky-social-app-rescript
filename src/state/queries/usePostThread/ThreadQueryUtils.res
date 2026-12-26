open ThreadQueryModel

let getThreadgateRecord = view => {
  let record = switch view {
  | Nullable.Value(view) => view.PostPresentationUi.record
  | _ => JsValue.toUnknown(Nullable.undefined)
  }
  if LexiconBindings.isType(PostPresentationUi.threadgateSchema, record) {
    switch view {
    | Nullable.Value(view) => Nullable.make(PostPresentationUi.checkedThreadgateRecord(view))
    | _ => Nullable.undefined
    }
  } else {
    Nullable.undefined
  }
}

let getPostRecord = PostPresentationUi.checkedRecord

let getRootPostAtUri = post => {
  if LexiconBindings.isType(PostPresentationUi.postSchema, RescriptAtproto.PostView.record(post)) {
    if !JsValue.isTruthy(getPostRecord(post).reply) {
      Nullable.make(RescriptAtproto.AtUri.make(RescriptAtproto.PostView.uri(post)))
    } else {
      let rootUri = switch getPostRecord(post).reply {
      | Nullable.Value(reply) =>
        switch reply.root {
        | Nullable.Value(root) => Nullable.make(root.uri)
        | _ => Nullable.undefined
        }
      | _ => Nullable.undefined
      }
      if JsValue.isTruthy(rootUri) {
        Nullable.make(
          RescriptAtproto.AtUri.make(
            Nullable.getUnsafe(Nullable.getUnsafe(getPostRecord(post).reply).root).uri,
          ),
        )
      } else {
        Nullable.undefined
      }
    }
  } else {
    Nullable.undefined
  }
}

@module("#/storage/hooks/dev-mode") external isDevMode: unit => bool = "isDevMode"
@set external setDevText: (postData, string) => unit = "text"
@get external devText: postData => string = "text"
type window
@val external window: window = "window"
@set external setThread: (window, Map.t<string, metadata>) => unit = "__thread"

type metadataInput = {
  item: apiItem,
  prevItem: Nullable.t<apiItem>,
  nextItem: Nullable.t<apiItem>,
  parentMetadata: Nullable.t<metadata>,
}

let optionalDepth = (item: Nullable.t<apiItem>) =>
  switch item {
  | Nullable.Value(item) => Nullable.make(item.depth)
  | _ => Nullable.undefined
  }

let countOrZero = count => JsValue.isTruthy(count) ? Nullable.getUnsafe(count) : 0.0

@get external inputItem: metadataInput => apiItem = "item"
@get external inputPrev: metadataInput => Nullable.t<apiItem> = "prevItem"
@get external inputNext: metadataInput => Nullable.t<apiItem> = "nextItem"
@get external inputParent: metadataInput => Nullable.t<metadata> = "parentMetadata"

let getTraversalMetadata = input => {
  let item = inputItem(input)
  let prevItem = inputPrev(input)
  let nextItem = inputNext(input)
  let parentMetadata = inputParent(input)
  if !LexiconBindings.isType(postSchema, item.value) {
    JsError.throwWithMessage("Expected thread item to be a post")
  }
  let repliesCount = checkedPostValue(item).post->RescriptAtproto.PostView.replyCount->countOrZero
  let repliesUnhydrated = checkedPostValue(item).moreReplies->countOrZero
  let metadata = {
    depth: item.depth,
    isLastChild: false,
    isLastSibling: false,
    // Top-level replies form separate branches. Deeper replies are filled in
    // during traversal.
    isPartOfLastBranchFromDepth: item.depth === 1.0 ? Nullable.make(1.0) : Nullable.undefined,
    nextItemDepth: optionalDepth(nextItem),
    parentMetadata,
    prevItemDepth: optionalDepth(prevItem),
    precedesChildReadMore: false,
    followsReadMoreUp: false,
    postData: {
      uri: item.uri,
      authorHandle: checkedPostValue(item).post
      ->RescriptAtproto.PostView.author
      ->RescriptAtproto.PostView.authorHandle,
    },
    repliesCount,
    repliesUnhydrated,
    repliesSeenCounter: 0.0,
    replyIndex: 0.0,
    skippedIndentIndices: Set.make(),
  }
  if isDevMode() {
    setDevText(metadata.postData, getPostRecord(checkedPostValue(item).post).text)
  }
  metadata
}

let storeTraversalMetadata = (metadatas, metadata: metadata) => {
  metadatas->Map.set(metadata.postData.uri, metadata)->ignore
  if isDevMode() {
    metadatas->Map.set(devText(metadata.postData), metadata)->ignore
    setThread(window, metadatas)
  }
}

@get external rawPrecedesChildReadMore: metadata => Nullable.t<bool> = "precedesChildReadMore"

@get external metadataDepth: metadata => float = "depth"
@get external metadataRepliesCount: metadata => float = "repliesCount"
@get external metadataPrevDepth: metadata => Nullable.t<float> = "prevItemDepth"
@get external metadataLastChild: metadata => bool = "isLastChild"
@get external metadataSkipped: metadata => Set.t<float> = "skippedIndentIndices"
@get external metadataRepliesSeen: metadata => float = "repliesSeenCounter"
@get external metadataUnhydrated: metadata => float = "repliesUnhydrated"
@get external metadataFollowsReadMore: metadata => bool = "followsReadMoreUp"

let getThreadPostUI = (metadata: metadata): postUi => {
  let depth = metadataDepth(metadata)
  let repliesCount = metadataRepliesCount(metadata)
  let prevItemDepth = metadataPrevDepth(metadata)
  let isLastChild = metadataLastChild(metadata)
  let skippedIndentIndices = metadataSkipped(metadata)
  let repliesSeenCounter = metadataRepliesSeen(metadata)
  let repliesUnhydrated = metadataUnhydrated(metadata)
  let precedesChildReadMore = rawPrecedesChildReadMore(metadata)
  let followsReadMoreUp = metadataFollowsReadMore(metadata)
  let isReplyAndHasReplies =
    depth > 0.0 &&
    repliesCount > 0.0 &&
    (repliesCount - repliesUnhydrated === repliesSeenCounter || repliesSeenCounter > 0.0)
  {
    isAnchor: depth === 0.0,
    showParentReplyLine: followsReadMoreUp ||
    (JsValue.isTruthy(prevItemDepth) &&
    Nullable.getUnsafe(prevItemDepth) !== 0.0 &&
    Nullable.getUnsafe(prevItemDepth) < depth),
    showChildReplyLine: depth < 0.0 || isReplyAndHasReplies,
    indent: depth,
    isLastChild,
    skippedIndentIndices,
    precedesChildReadMore: precedesChildReadMore->Nullable.toOption->Option.getOr(false),
  }
}

type restrictedInput = {
  depth: float,
  prevItemDepth: Nullable.t<float>,
  nextItemDepth: Nullable.t<float>,
}

@get external restrictedDepth: restrictedInput => float = "depth"
@get external restrictedPrevDepth: restrictedInput => Nullable.t<float> = "prevItemDepth"

let getThreadPostNoUnauthenticatedUI = (input: restrictedInput): restrictedUi => {
  let depth = restrictedDepth(input)
  let prevItemDepth = restrictedPrevDepth(input)
  {
    showChildReplyLine: depth < 0.0,
    showParentReplyLine: JsValue.isTruthy(prevItemDepth) &&
    Nullable.getUnsafe(prevItemDepth) < depth,
  }
}
