open ThreadQueryModel

type params = {
  anchor: Nullable.t<string>,
  branchingFactor: option<float>,
  below: float,
  sort: HeaderDropdown.sort,
}

type otherParams = {anchor: Nullable.t<string>}

type response = {
  thread: Nullable.t<array<apiItem>>,
  threadgate: Nullable.t<PostPresentationUi.threadgateView>,
  hasOtherReplies: Nullable.t<bool>,
}

type otherResponse = {thread: Nullable.t<array<apiItem>>}

type result = {
  thread: array<apiItem>,
  threadgate: Nullable.t<PostPresentationUi.threadgateView>,
  hasOtherReplies: bool,
}

type meta = {mutable hasOtherReplies: bool}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getPostThreadV2: RescriptAtproto.Client.method<params, response> = "getPostThreadV2"

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getPostThreadOtherV2: RescriptAtproto.Client.method<otherParams, otherResponse> =
  "getPostThreadOtherV2"

@module("#/env") external isWeb: bool = "IS_WEB"

let knownLikers = post =>
  switch RescriptAtproto.PostView.viewer(post) {
  | Nullable.Value(viewer) => PostModeration.knownLikers(viewer)
  | _ => Nullable.undefined
  }

let hasActors = likers =>
  switch likers {
  | Nullable.Value(likers) =>
    JsValue.isTruthy(JsArray.rawLength(Nullable.getUnsafe(PostModeration.knownLikerActors(likers))))
  | _ => false
  }

type likerPatch = {knownLikers: PostModeration.knownLikers}
external copiedViewer: dict<unknown> => RescriptAtproto.PostView.viewer = "%identity"

let withKnownLikers = (viewer, likers) =>
  if isWeb {
    let copy = dict{}
    switch viewer {
    | Nullable.Value(viewer) => JsObject.copyOwnEnumerableTo(copy, viewer)
    | _ => ()
    }
    JsObject.defineProperty(
      copy,
      JsObject.String("knownLikers"),
      {
        value: JsValue.toUnknown(likers),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )->ignore
    copiedViewer(copy)
  } else {
    Nullable.getUnsafe(JsObject.copyWithOverrides(viewer, {knownLikers: likers}))
  }

@get
external resultThreadgate: result => Nullable.t<PostPresentationUi.threadgateView> = "threadgate"

let makeSelect = () =>
  data => {
    let record = ThreadQueryUtils.getThreadgateRecord(resultThreadgate(data))
    if JsValue.isTruthy(resultThreadgate(data)) && JsValue.isTruthy(record) {
      PostPresentationUi.setThreadgateRecord(
        Nullable.getUnsafe(resultThreadgate(data)),
        Nullable.getUnsafe(record),
      )
    }
    data
  }

let select = makeSelect()

let fetch = async (
  qc,
  client,
  anchor: Nullable.t<string>,
  view: HeaderDropdown.view,
  below,
  sort,
  ctx: ReactQuery.queryContext<meta>,
) => {
  let placeholder = QueryCache.getThreadPlaceholder(qc, Nullable.getUnsafe(anchor))
  let data = await RescriptAtproto.Client.call(
    client,
    getPostThreadV2,
    {
      anchor,
      branchingFactor: view === #linear
        ? Some(ThreadQueryConstants.\"LINEAR_VIEW_BF")
        : ThreadQueryConstants.\"TREE_VIEW_BF",
      below,
      sort,
    },
  )
  let cachedKnownLikers = switch placeholder {
  | Nullable.Value(placeholder)
    if JsValue.isTruthy(placeholder) &&
    LexiconBindings.isType(ThreadQueryModel.postSchema, placeholder.value) =>
    knownLikers(placeholder.value.post)
  | _ => Nullable.undefined
  }
  if hasActors(cachedKnownLikers) {
    let anchorItem = switch data.thread {
    | Nullable.Value(thread) =>
      JsArray.findRaw(thread, item => item.uri === Nullable.getUnsafe(anchor))
    | _ => Nullable.undefined
    }
    switch anchorItem {
    | Nullable.Value(item)
      if JsValue.isTruthy(item) &&
      LexiconBindings.isType(postSchema, item.value) &&
      !hasActors(knownLikers(checkedPostValue(item).post)) =>
      let target = checkedPostValue(item).post
      RescriptAtproto.PostView.setViewer(
        target,
        withKnownLikers(
          RescriptAtproto.PostView.viewer(checkedPostValue(item).post),
          Nullable.getUnsafe(cachedKnownLikers),
        ),
      )
    | _ => ()
    }
  }

  // This assignment happens even when the previous metadata object is reused.
  let previousMeta = ReactQuery.queryMeta(ctx)
  ReactQuery.setQueryMeta(
    ctx,
    JsValue.isTruthy(previousMeta) ? Nullable.getUnsafe(previousMeta) : {hasOtherReplies: false},
  )
  if JsValue.isTruthy(data.hasOtherReplies) {
    Nullable.getUnsafe(ReactQuery.queryMeta(ctx)).hasOtherReplies = true
  }
  let thread = data.thread
  select({
    thread: JsValue.isTruthy(thread) ? Nullable.getUnsafe(thread) : [],
    threadgate: data.threadgate,
    hasOtherReplies: JsValue.isTruthy(
      Nullable.getUnsafe(ReactQuery.queryMeta(ctx)).hasOtherReplies,
    ),
  })
}

// A validated placeholder has the same open API item representation; keep its
// actual object identity and fields rather than rebuilding the record.
external placeholderItem: ThreadQueryViews.placeholder => apiItem = "%identity"

let placeholderData = (qc, anchor: Nullable.t<string>) =>
  if JsValue.isTruthy(anchor) {
    let placeholder = QueryCache.getThreadPlaceholder(qc, Nullable.getUnsafe(anchor))
    Some({
      thread: JsValue.isTruthy(placeholder)
        ? [placeholderItem(Nullable.getUnsafe(placeholder))]
        : [],
      threadgate: Nullable.undefined,
      hasOtherReplies: false,
    })
  } else {
    None
  }

let fetchOther = async (client, anchor) =>
  await RescriptAtproto.Client.call(client, getPostThreadOtherV2, {anchor: anchor})
