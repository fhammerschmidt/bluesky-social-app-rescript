open ThreadQueryModel

type restrictedValue
type notFoundValue
type blockedValue

@module("#/lexicons") @scope(("app", "bsky", "unspecced", "defs"))
external restrictedSchema: LexiconBindings.schema<restrictedValue> = "threadItemNoUnauthenticated"

@module("#/lexicons") @scope(("app", "bsky", "unspecced", "defs"))
external notFoundSchema: LexiconBindings.schema<notFoundValue> = "threadItemNotFound"

@module("#/lexicons") @scope(("app", "bsky", "unspecced", "defs"))
external blockedSchema: LexiconBindings.schema<blockedValue> = "threadItemBlocked"

let isPost = (item: apiItem) => LexiconBindings.isType(postSchema, item.value)
let isRestricted = (item: apiItem) => LexiconBindings.isType(restrictedSchema, item.value)
let isNotFound = (item: apiItem) => LexiconBindings.isType(notFoundSchema, item.value)
let isBlocked = (item: apiItem) => LexiconBindings.isType(blockedSchema, item.value)

@get external itemUri: apiItem => string = "uri"
@get external itemDepth: apiItem => float = "depth"
@get external blurred: ThreadQueryViews.row => bool = "isBlurred"
@get external rowDepth: ThreadQueryViews.row => float = "depth"
@set external setRestrictedUi: (ThreadQueryViews.row, restrictedUi) => unit = "ui"

type options = {
  threadgateHiddenReplies: Set.t<string>,
  moderationOpts: ProfileModeration.options,
  skipModerationHandling: Nullable.t<bool>,
}

type collected = {
  threadItems: array<ThreadQueryViews.row>,
  otherThreadItems: array<ThreadQueryViews.row>,
  metadatas: Map.t<string, metadata>,
}

let parentUri = item => {
  let uri = switch ThreadQueryUtils.getPostRecord(checkedPostValue(item).post).reply {
  | Nullable.Value(reply) =>
    switch reply.parent {
    | Nullable.Value(parent) => Nullable.make(parent.uri)
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }
  JsValue.isTruthy(uri) ? Nullable.getUnsafe(uri) : ""
}

let makePost = (item, moderationOpts, threadgateHiddenReplies) =>
  ThreadQueryViews.threadPost({
    uri: itemUri(item),
    depth: itemDepth(item),
    value: checkedPostValue(item),
    moderationOpts,
    threadgateHiddenReplies,
  })

let updateReplyIndex = (parentMetadata, metadata) =>
  switch parentMetadata {
  | Nullable.Value(parent) => Nullable.getUnsafe(metadata).replyIndex = parent.repliesSeenCounter
  | _ => ()
  }

let markSeen = parentMetadata =>
  switch parentMetadata {
  | Nullable.Value(parent) => parent.repliesSeenCounter = parent.repliesSeenCounter + 1.0
  | _ => ()
  }

let depthOf = item =>
  switch item {
  | Nullable.Value(item) => Nullable.make(itemDepth(item))
  | _ => Nullable.undefined
  }

let collectParents = (thread, index, threadItems, moderationOpts, threadgateHiddenReplies) => {
  let parentIndex = ref(index - 1.0)
  while parentIndex.contents >= 0.0 {
    let parent = JsArray.getAtNumber(thread, parentIndex.contents)
    if isRestricted(parent) {
      let post = ThreadQueryViews.threadPostNoUnauthenticated(parent)
      let depth = itemDepth(parent)
      let nextItemDepth = depthOf(JsArray.getNullableNumber(thread, parentIndex.contents + 1.0))
      setRestrictedUi(
        post,
        ThreadQueryUtils.getThreadPostNoUnauthenticatedUI({
          depth,
          prevItemDepth: Nullable.undefined,
          nextItemDepth,
        }),
      )
      threadItems->Array.unshift(post)->ignore
      break
    } else if isNotFound(parent) {
      threadItems->Array.unshift(ThreadQueryViews.threadPostNotFound(parent))->ignore
      break
    } else if isBlocked(parent) {
      threadItems->Array.unshift(ThreadQueryViews.threadPostBlocked(parent))->ignore
      break
    } else if isPost(parent) {
      threadItems->Array.unshift(makePost(parent, moderationOpts, threadgateHiddenReplies))->ignore
    }
    parentIndex := parentIndex.contents - 1.0
  }
}

let collectModeratedChildren = (
  thread,
  branch: ThreadQueryAssembly.branch,
  otherThreadItems,
  metadatas,
  moderationOpts,
  threadgateHiddenReplies,
) => {
  let childIndex = ref(branch.start + 1.0)
  while childIndex.contents <= branch.end {
    let child = JsArray.getAtNumber(thread, childIndex.contents)
    if isPost(child) {
      let childParentMetadata = JsMap.getRaw(metadatas, parentUri(child))
      let childMetadata = ThreadQueryUtils.getTraversalMetadata({
        item: child,
        prevItem: JsArray.getNullableNumber(thread, childIndex.contents - 1.0),
        nextItem: JsArray.getNullableNumber(thread, childIndex.contents + 1.0),
        parentMetadata: childParentMetadata,
      })
      ThreadQueryUtils.storeTraversalMetadata(metadatas, childMetadata)
      updateReplyIndex(childParentMetadata, Nullable.make(childMetadata))
      let childPost = makePost(child, moderationOpts, threadgateHiddenReplies)
      if blurred(childPost) {
        childIndex := ThreadQueryAssembly.getBranch(
          thread,
          childIndex.contents,
          itemDepth(child),
        ).end
      } else {
        otherThreadItems->Array.push(childPost)->ignore
        markSeen(childParentMetadata)
      }
    } else {
      break
    }
    childIndex := childIndex.contents + 1.0
  }
}

let collectThreadRows = (thread, options: options): collected => {
  let {threadgateHiddenReplies, moderationOpts, skipModerationHandling} = options
  let threadItems = []
  let otherThreadItems = []
  let metadatas = Map.make()

  let index = ref(0.0)
  while index.contents < JsArray.rawLength(thread) {
    let item = JsArray.getAtNumber(thread, index.contents)
    let parentMetadata = ref(Nullable.undefined)
    let metadata = ref(Nullable.undefined)
    if isPost(item) {
      parentMetadata := JsMap.getRaw(metadatas, parentUri(item))
      let value = ThreadQueryUtils.getTraversalMetadata({
        item,
        parentMetadata: parentMetadata.contents,
        prevItem: JsArray.atNullable(thread, index.contents - 1.0),
        nextItem: JsArray.atNullable(thread, index.contents + 1.0),
      })
      metadata := Nullable.make(value)
      ThreadQueryUtils.storeTraversalMetadata(metadatas, value)
    }

    if itemDepth(item) < 0.0 {
      // Parents are added by walking upwards when the anchor is reached.
      ()
    } else if itemDepth(item) === 0.0 {
      if isRestricted(item) {
        threadItems->Array.push(ThreadQueryViews.threadPostNoUnauthenticated(item))->ignore
      } else if isNotFound(item) {
        threadItems->Array.push(ThreadQueryViews.threadPostNotFound(item))->ignore
      } else if isBlocked(item) {
        threadItems->Array.push(ThreadQueryViews.threadPostBlocked(item))->ignore
      } else if isPost(item) {
        threadItems->Array.push(makePost(item, moderationOpts, threadgateHiddenReplies))->ignore
        collectParents(thread, index.contents, threadItems, moderationOpts, threadgateHiddenReplies)
      }
    } else if itemDepth(item) > 0.0 {
      // Unavailable replies are not expected from the API; skip their branch.
      if isRestricted(item) || isNotFound(item) || isBlocked(item) {
        index := ThreadQueryAssembly.getBranch(thread, index.contents, itemDepth(item)).end
      } else if isPost(item) {
        updateReplyIndex(parentMetadata.contents, metadata.contents)
        let post = makePost(item, moderationOpts, threadgateHiddenReplies)

        if !blurred(post) || JsValue.isTruthy(skipModerationHandling) {
          threadItems->Array.push(post)->ignore
          markSeen(parentMetadata.contents)
        } else {
          let parentIsTopLevelReply = rowDepth(post) === 1.0
          let branch = ThreadQueryAssembly.getBranch(thread, index.contents, itemDepth(item))
          if parentIsTopLevelReply {
            otherThreadItems->Array.push(post)->ignore
            collectModeratedChildren(
              thread,
              branch,
              otherThreadItems,
              metadatas,
              moderationOpts,
              threadgateHiddenReplies,
            )
          }
          index := branch.end
        }
      }
    }
    index := index.contents + 1.0
  }
  {threadItems, otherThreadItems, metadatas}
}
