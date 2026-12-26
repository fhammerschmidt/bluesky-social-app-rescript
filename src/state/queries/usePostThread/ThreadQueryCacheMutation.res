open ThreadQueryModel

type params = {view: [#tree | #linear], below: float}

type options = {
  queryClient: ReactQuery.client,
  postThreadQueryKey: ThreadQueryKeys.key,
  postThreadOtherQueryKey: ThreadQueryKeys.otherKey,
  params: params,
}

type mutator = {
  insertReplies: (string, array<apiItem>) => unit,
  deletePost: apiItem => unit,
}

type cacheData = {thread: array<apiItem>}

@get external queryClient: options => ReactQuery.client = "queryClient"
@get external threadKey: options => ThreadQueryKeys.key = "postThreadQueryKey"
@get external otherKey: options => ThreadQueryKeys.otherKey = "postThreadOtherQueryKey"
@get external queryParams: options => params = "params"
@get external view: params => [#tree | #linear] = "view"
@get external below: params => float = "below"
@get external itemUri: apiItem => string = "uri"
@get external itemValue: apiItem => apiValue = "value"
@get external itemDepth: apiItem => float = "depth"

@module("#/env") external isWeb: bool = "IS_WEB"

@get external optimisticReplyCount: PostShadow.patch => Nullable.t<float> = "optimisticReplyCount"
@obj external replyCountPatch: (~optimisticReplyCount: float) => PostShadow.patch = ""

let isPost = item => LexiconBindings.isType(postSchema, itemValue(item))

let copyThread = thread => {
  let copy = []
  for item of Array.asIterable(thread) {
    copy->Array.push(item)->ignore
  }
  copy
}

type threadOverride = {thread: array<apiItem>}
external copiedCacheData: dict<unknown> => cacheData = "%identity"

// The original native target uses Object.assign, evaluating the override
// before copying the source. Web spread copies the source first.
let copyWithThread = (data: cacheData, transform) =>
  if isWeb {
    let copy = JsObject.omitOwnEnumerable(data, [])
    JsObject.defineProperty(
      copy,
      JsObject.String("thread"),
      {
        value: JsValue.toUnknown(transform(data.thread)),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )->copiedCacheData
  } else {
    JsObject.copyWithOverrides(data, {thread: transform(data.thread)})
  }

let copyWithComputedThread = (data: cacheData, thread) =>
  if isWeb {
    let copy = JsObject.omitOwnEnumerable(data, [])
    JsObject.defineProperty(
      copy,
      JsObject.String("thread"),
      {value: JsValue.toUnknown(thread), enumerable: true, configurable: true, writable: true},
    )->copiedCacheData
  } else {
    JsObject.copyWithOverrides(data, {thread: thread})
  }

let insertIntoThread = (queryClient, params, parentUri, replies, thread) => {
  let index = ref(0.0)
  while index.contents < JsArray.rawLength(thread) {
    let parent = JsArray.getAtNumber(thread, index.contents)
    if isPost(parent) && itemUri(parent) === parentUri {
      let shadow = PostShadow.dangerousGetPostShadow(checkedPostValue(parent).post)
      let prevOptimisticCount = switch shadow {
      | Nullable.Value(shadow) => optimisticReplyCount(shadow)
      | _ => Nullable.undefined
      }
      let prevReplyCount = RescriptAtproto.PostView.replyCount(checkedPostValue(parent).post)
      let currentReplyCount =
        (
          Nullable.isNullable(prevOptimisticCount)
            ? prevReplyCount->Nullable.toOption->Option.getOr(0.0)
            : Nullable.getUnsafe(prevOptimisticCount)
        ) + 1.0

      // Traversal reads the optimistic count from the actual cached post,
      // and the shadow notification triggers the corresponding rerender.
      RescriptAtproto.PostView.setReplyCount(checkedPostValue(parent).post, currentReplyCount)
      PostShadow.updatePostShadow(
        queryClient,
        RescriptAtproto.PostView.uri(checkedPostValue(parent).post),
        replyCountPatch(~optimisticReplyCount=currentReplyCount),
      )

      let opDid = switch ThreadQueryUtils.getRootPostAtUri(checkedPostValue(parent).post) {
      | Nullable.Value(uri) => Nullable.make(RescriptAtproto.AtUri.host(uri))
      | _ => Nullable.undefined
      }
      let nextPreexistingItem = JsArray.atNullable(thread, index.contents + 1.0)
      let isEndOfReplyChain =
        !JsValue.isTruthy(nextPreexistingItem) ||
        itemDepth(Nullable.getUnsafe(nextPreexistingItem)) <= itemDepth(parent)
      let isParentRoot = itemDepth(parent) === 0.0
      let isParentBelowRoot = itemDepth(parent) > 0.0
      let optimisticReply = JsArray.atNullable(replies, 0.0)
      let optimisticValue = switch optimisticReply {
      | Nullable.Value(item) => Nullable.make(itemValue(item))
      | _ => Nullable.undefined
      }
      let opIsReplier =
        LexiconBindings.isType(postSchema, optimisticValue) &&
        opDid ===
          Nullable.make(
            RescriptAtproto.PostView.authorDid(
              checkedPostValue(Nullable.getUnsafe(optimisticReply)).post,
            ),
          )

      let canAlwaysInsertReplies =
        isParentRoot ||
        view(params) === #tree && isParentBelowRoot ||
        (view(params) === #linear && isEndOfReplyChain)
      let shouldReplaceWithOPReplies = view(params) === #linear && opIsReplier && isParentBelowRoot

      if canAlwaysInsertReplies || shouldReplaceWithOPReplies {
        let branch = ThreadQueryAssembly.getBranch(thread, index.contents, itemDepth(parent))
        let itemsToRemove = shouldReplaceWithOPReplies ? branch.length : 0.0
        let itemsToInsert =
          replies
          ->JsArray.mapWithIndex((reply, replyIndex) => {
            reply.depth = itemDepth(parent) + 1.0 + Int.toFloat(replyIndex)
            reply
          })
          ->JsArray.filter(reply => itemDepth(reply) <= below(params))
        thread
        ->JsArray.spliceInsertSpread(index.contents + 1.0, itemsToRemove, itemsToInsert)
        ->ignore
      }
    }
    index := index.contents + 1.0
  }
  thread
}

let deleteFromThread = (post, thread) => {
  let index = ref(0.0)
  while index.contents < JsArray.rawLength(thread) {
    let existingPost = JsArray.getAtNumber(thread, index.contents)
    if isPost(post) && itemUri(existingPost) === itemUri(post) {
      let branch = ThreadQueryAssembly.getBranch(thread, index.contents, itemDepth(existingPost))
      thread->JsArray.spliceRemoveAt(branch.start, branch.length)->ignore
      break
    }
    index := index.contents + 1.0
  }
  thread
}

let createInsertUpdater = (queryClient, params, parentUri, replies) =>
  data =>
    if JsValue.isTruthy(data) {
      Nullable.make(
        copyWithThread(Nullable.getUnsafe(data), thread =>
          insertIntoThread(queryClient, params, parentUri, replies, copyThread(thread))
        ),
      )
    } else {
      Nullable.undefined
    }

let createCacheMutator = options => {
  let queryClient = queryClient(options)
  let threadKey = threadKey(options)
  let otherKey = otherKey(options)
  let params = queryParams(options)
  {
    insertReplies: (parentUri, replies) => {
      queryClient
      ->ReactQuery.updateQueryData(
        threadKey,
        createInsertUpdater(queryClient, params, parentUri, replies),
      )
      ->ignore
      queryClient
      ->ReactQuery.updateQueryData(
        otherKey,
        createInsertUpdater(queryClient, params, parentUri, replies),
      )
      ->ignore
    },
    deletePost: post => {
      queryClient
      ->ReactQuery.updateQueryData(threadKey, (data: Nullable.t<cacheData>) =>
        if JsValue.isTruthy(data) {
          let data = Nullable.getUnsafe(data)
          let thread = deleteFromThread(post, copyThread(data.thread))
          Nullable.make(copyWithComputedThread(data, thread))
        } else {
          Nullable.undefined
        }
      )
      ->ignore
    },
  }
}
