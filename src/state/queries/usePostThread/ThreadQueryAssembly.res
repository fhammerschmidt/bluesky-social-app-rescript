open ThreadQueryModel
open ThreadQueryViews

type branch = {start: float, end: float, length: float}

/// Inclusive bounds of a parent and all of its descendants (not siblings).
let getBranch = (thread: array<apiItem>, branchStartIndex, branchStartDepth) => {
  let end = ref(branchStartIndex)
  let index = ref(branchStartIndex + 1.0)
  while index.contents < JsArray.rawLength(thread) {
    let next = JsArray.getAtNumber(thread, index.contents)
    if next.depth > branchStartDepth {
      end := index.contents
    } else {
      end := index.contents - 1.0
      break
    }
    index := index.contents + 1.0
  }
  {start: branchStartIndex, end: end.contents, length: end.contents - branchStartIndex}
}

type buildInput = {
  threadItems: array<row>,
  otherThreadItems: array<row>,
  serverOtherThreadItems: array<row>,
  isLoading: bool,
  hasSession: bool,
  otherItemsVisible: bool,
  hasOtherThreadItems: bool,
  showOtherItems: unit => unit,
}

@get external inputItems: buildInput => array<row> = "threadItems"
@get external inputOtherItems: buildInput => array<row> = "otherThreadItems"
@get external inputServerOther: buildInput => array<row> = "serverOtherThreadItems"
@get external inputLoading: buildInput => bool = "isLoading"
@get external inputSession: buildInput => bool = "hasSession"
@get external inputOtherVisible: buildInput => bool = "otherItemsVisible"
@get external inputHasOther: buildInput => bool = "hasOtherThreadItems"
@get external inputShowOther: buildInput => unit => unit = "showOtherItems"

@get external rowValue: row => postValue = "value"
@get external rowDepth: row => float = "depth"

let replyDisabled = row =>
  switch RescriptAtproto.PostView.viewer(rowValue(row).post) {
  | Nullable.Value(viewer) => RescriptAtproto.PostView.replyDisabled(viewer)
  | _ => Nullable.undefined
  }

type assemblyMode = PlaceholderRows | RegularRows

type rowsInput = {
  threadItems: array<row>,
  otherThreadItems: array<row>,
  serverOtherThreadItems: array<row>,
  mode: assemblyMode,
  hasSession: bool,
  otherItemsVisible: bool,
  hasOtherThreadItems: bool,
  showOtherItems: unit => unit,
}

let buildRows = (
  {
    threadItems,
    otherThreadItems,
    serverOtherThreadItems,
    mode,
    hasSession,
    otherItemsVisible,
    hasOtherThreadItems,
    showOtherItems,
  }: rowsInput,
) => {
  // The source is memoized. Spread it without modifying the original.
  let items = []
  for item of Array.asIterable(threadItems) {
    items->Array.push(item)->ignore
  }

  switch mode {
  | PlaceholderRows =>
    let anchorPost = JsArray.atNullable(items, 0.0)
    let cachedAnchor = if JsValue.isTruthy(anchorPost) {
      switch Nullable.getUnsafe(anchorPost) {
      | Post(_) as post => Some(post)
      | _ => None
      }
    } else {
      None
    }
    let skeletonReplies = switch cachedAnchor {
    | Some(post) =>
      RescriptAtproto.PostView.replyCount(rowValue(post).post)->Nullable.toOption->Option.getOr(4.0)
    | None => 4.0
    }

    if JsArray.rawLength(items) === 0.0 {
      items->Array.push(skeleton({key: "anchor-skeleton", item: #anchor}))->ignore
    }

    if hasSession {
      switch cachedAnchor {
      | Some(post) =>
        if replyDisabled(post) !== Nullable.make(true) {
          items->Array.push(ReplyComposer({key: "replyComposer"}))->ignore
        }
      | None => items->Array.push(skeleton({key: "replyComposer", item: #replyComposer}))->ignore
      }
    }

    let index = ref(0.0)
    while index.contents < skeletonReplies {
      items
      ->Array.push(
        skeleton({
          key: "anchor-skeleton-reply-" ++ Float.toString(index.contents),
          item: #reply,
        }),
      )
      ->ignore
      index := index.contents + 1.0
    }
  | RegularRows =>
    let index = ref(0.0)
    while index.contents < JsArray.rawLength(items) {
      let item = JsArray.getAtNumber(items, index.contents)
      switch item {
      | Post(_) if rowDepth(item) === 0.0 && !JsValue.isTruthy(replyDisabled(item)) && hasSession =>
        items
        ->JsArray.spliceInsertAt(index.contents + 1.0, 0.0, ReplyComposer({key: "replyComposer"}))
        ->ignore
        break
      | _ => ()
      }
      index := index.contents + 1.0
    }

    if JsValue.isTruthy(JsArray.rawLength(otherThreadItems)) || hasOtherThreadItems {
      if otherItemsVisible {
        items->JsArray.pushSpread(otherThreadItems)->ignore
        items->JsArray.pushSpread(serverOtherThreadItems)->ignore
      } else {
        items
        ->Array.push(ShowOtherReplies({key: "showOtherReplies", onPress: showOtherItems}))
        ->ignore
      }
    }
  }
  items
}

let buildThread = input => {
  let threadItems = inputItems(input)
  let otherThreadItems = inputOtherItems(input)
  let serverOtherThreadItems = inputServerOther(input)
  let isLoading = inputLoading(input)
  let hasSession = inputSession(input)
  let otherItemsVisible = inputOtherVisible(input)
  let hasOtherThreadItems = inputHasOther(input)
  let showOtherItems = inputShowOther(input)

  let mode = JsValue.isTruthy(isLoading) ? PlaceholderRows : RegularRows
  buildRows({
    threadItems,
    otherThreadItems,
    serverOtherThreadItems,
    mode,
    hasSession,
    otherItemsVisible,
    hasOtherThreadItems,
    showOtherItems,
  })
}
