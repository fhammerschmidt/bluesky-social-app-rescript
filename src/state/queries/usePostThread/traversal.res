open ThreadQueryModel

type view = [#tree | #linear]

type options = {
  threadgateHiddenReplies: Set.t<string>,
  moderationOpts: ProfileModeration.options,
  view: view,
  skipModerationHandling: Nullable.t<bool>,
}

type result = {
  threadItems: array<ThreadQueryViews.row>,
  otherThreadItems: array<ThreadQueryViews.row>,
}

@get external rowUri: ThreadQueryViews.row => string = "uri"
@get external rowDepth: ThreadQueryViews.row => float = "depth"
@get external rowValue: ThreadQueryViews.row => postValue = "value"
@get external moreParents: postValue => bool = "moreParents"
@set external setPostUi: (ThreadQueryViews.row, postUi) => unit = "ui"

@get external upcoming: metadata => Nullable.t<metadata> = "upcomingParentReadMore"
@set external setUpcoming: (metadata, metadata) => unit = "upcomingParentReadMore"

@get external parentMetadata: metadata => metadata = "parentMetadata"

let annotateChild = (metadata: metadata, item, prevItem, nextItem) => {
  // Adjacent rows may differ after dropping moderated descendants.
  switch prevItem {
  | Nullable.Value(ThreadQueryViews.Post(_) as post) =>
    metadata.prevItemDepth = Nullable.make(rowDepth(post))
  | _ => ()
  }
  switch nextItem {
  | Nullable.Value(ThreadQueryViews.Post(_) as post) =>
    metadata.nextItemDepth = Nullable.make(rowDepth(post))
  | _ => ()
  }
  let isLastSiblingDueToMissingReplies =
    metadata.replyIndex === parentMetadata(metadata).repliesSeenCounter - 1.0
  let isImplicitlyLastSibling =
    metadata.nextItemDepth === Nullable.undefined ||
      Nullable.getUnsafe(metadata.nextItemDepth) < metadata.depth
  metadata.isLastSibling = isImplicitlyLastSibling || isLastSiblingDueToMissingReplies
  metadata.isLastChild =
    metadata.nextItemDepth === Nullable.undefined ||
      Nullable.getUnsafe(metadata.nextItemDepth) <= metadata.depth
  if metadata.isLastSibling {
    metadata.isPartOfLastBranchFromDepth = Nullable.make(metadata.depth)

    // Keep the original nested condition; traversal policy is not being
    // changed by this migration.
    if (
      !metadata.isLastSibling &&
      JsValue.isTruthy(parentMetadata(metadata).isPartOfLastBranchFromDepth)
    ) {
      metadata.isPartOfLastBranchFromDepth = parentMetadata(metadata).isPartOfLastBranchFromDepth
    }
  }
  if parentMetadata(metadata).repliesUnhydrated > 0.0 && metadata.isLastSibling {
    setUpcoming(metadata, parentMetadata(metadata))
  }
  if JsValue.isTruthy(upcoming(parentMetadata(metadata))) {
    setUpcoming(metadata, Nullable.getUnsafe(upcoming(parentMetadata(metadata))))
  }
  // Each child owns its own set, not the parent's live mutable set.
  let indices = []
  for index of Set.asIterable(parentMetadata(metadata).skippedIndentIndices) {
    indices->Array.push(index)->ignore
  }
  metadata.skippedIndentIndices = indices->Set.fromArray
  if parentMetadata(metadata).repliesUnhydrated <= 0.0 && metadata.isLastSibling {
    metadata.skippedIndentIndices->Set.add(rowDepth(item) - 2.0)->ignore
  }
}

let shouldReadMoreParent = (view, metadata: metadata) =>
  view === #tree &&
  JsValue.isTruthy(upcoming(metadata)) &&
  JsValue.isTruthy(metadata.isPartOfLastBranchFromDepth) &&
  Nullable.getUnsafe(metadata.isPartOfLastBranchFromDepth) >=
  Nullable.getUnsafe(upcoming(metadata)).depth &&
  (metadata.nextItemDepth === Nullable.undefined ||
    Nullable.getUnsafe(metadata.nextItemDepth) <= Nullable.getUnsafe(upcoming(metadata)).depth)

let annotateSubset = (subset, metadatas, view) => {
  let index = ref(0.0)
  while index.contents < JsArray.rawLength(subset) {
    let item = JsArray.getAtNumber(subset, index.contents)
    let prevItem = JsArray.atNullable(subset, index.contents - 1.0)
    let nextItem = JsArray.atNullable(subset, index.contents + 1.0)
    switch item {
    | ThreadQueryViews.Post(_) =>
      let rawMetadata = JsMap.getRaw(metadatas, rowUri(item))
      if JsValue.isTruthy(rawMetadata) {
        let metadata = Nullable.getUnsafe(rawMetadata)
        if JsValue.isTruthy(metadata.parentMetadata) {
          annotateChild(metadata, item, prevItem, nextItem)
        }

        if metadata.repliesUnhydrated > 0.0 && metadata.isLastChild {
          metadata.precedesChildReadMore = true
          subset
          ->JsArray.spliceInsertAt(index.contents + 1.0, 0.0, ThreadQueryViews.readMore(metadata))
          ->ignore
          index := index.contents + 1.0
        }
        if shouldReadMoreParent(view, metadata) {
          subset
          ->JsArray.spliceInsertAt(
            index.contents + 1.0,
            0.0,
            ThreadQueryViews.readMore(Nullable.getUnsafe(upcoming(metadata))),
          )
          ->ignore
          index := index.contents + 1.0
        }
        if moreParents(rowValue(item)) {
          metadata.followsReadMoreUp = true
          subset
          ->JsArray.spliceInsertAt(index.contents, 0.0, ThreadQueryViews.readMoreUp(metadata))
          ->ignore
          index := index.contents + 1.0
        }
        setPostUi(item, ThreadQueryUtils.getThreadPostUI(metadata))
      }
    | _ => ()
    }
    index := index.contents + 1.0
  }
}

@get external hiddenReplies: options => Set.t<string> = "threadgateHiddenReplies"
@get external moderationOpts: options => ProfileModeration.options = "moderationOpts"
@get external view: options => view = "view"
@get external skipModeration: options => Nullable.t<bool> = "skipModerationHandling"

let sortAndAnnotateThreadItems = (thread, options): result => {
  let threadgateHiddenReplies = hiddenReplies(options)
  let moderationOpts = moderationOpts(options)
  let view = view(options)
  let skipModerationHandling = skipModeration(options)
  let collected = ThreadQueryCollect.collectThreadRows(
    thread,
    {threadgateHiddenReplies, moderationOpts, skipModerationHandling},
  )
  annotateSubset(collected.threadItems, collected.metadatas, view)
  annotateSubset(collected.otherThreadItems, collected.metadatas, view)
  {threadItems: collected.threadItems, otherThreadItems: collected.otherThreadItems}
}

let getBranch = ThreadQueryAssembly.getBranch
let buildThread = ThreadQueryAssembly.buildThread
