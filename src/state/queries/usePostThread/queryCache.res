open ThreadQueryModel

type threadgate = PostPresentationUi.threadgateView
type context = {postThreadQueryKey: ReactQuery.queryKey}

@module("#/state/queries/usePostThread/context")
external usePostThreadContext: unit => Nullable.t<context> = "usePostThreadContext"

@module("#/env") external isWeb: bool = "IS_WEB"

@get external itemValue: apiItem => apiValue = "value"
@get external itemDepth: apiItem => float = "depth"

type threadgateOverride = {threadgate: threadgate}
type postOverride = {post: RescriptAtproto.PostView.t}
type valueOverride = {value: postValue}

external copiedApiItem: dict<unknown> => apiItem = "%identity"

let define = (target, key, value) =>
  JsObject.defineProperty(
    target,
    JsObject.String(key),
    {
      value: JsValue.toUnknown(value),
      enumerable: true,
      configurable: true,
      writable: true,
    },
  )

let withThreadgate = (item, threadgate) =>
  if isWeb {
    // Web spread copies from the outside in; preserve raw enumerable keys.
    let itemCopy = JsObject.omitOwnEnumerable(item, [])
    let valueCopy = JsObject.omitOwnEnumerable(itemValue(item), [])
    let postCopy = JsObject.omitOwnEnumerable(checkedPostValue(item).post, [])
    postCopy->define("threadgate", threadgate)->ignore
    valueCopy->define("post", postCopy)->ignore
    itemCopy->define("value", valueCopy)->copiedApiItem
  } else {
    // Native Babel evaluates the nested override before copying each source.
    JsObject.copyWithOverrides(
      item,
      {
        value: JsObject.copyWithOverrides(
          checkedPostValue(item),
          {
            post: JsObject.copyWithOverrides(checkedPostValue(item).post, {threadgate: threadgate}),
          },
        ),
      },
    )
  }

let updateThreadgateRows = (thread, threadgate) => {
  let index = ref(0.0)
  while index.contents < JsArray.rawLength(thread) {
    let item = JsArray.getAtNumber(thread, index.contents)
    if LexiconBindings.isType(postSchema, itemValue(item)) && itemDepth(item) === 0.0 {
      thread->JsArray.spliceInsertAt(index.contents, 1.0, withThreadgate(item, threadgate))->ignore
    }
    index := index.contents + 1.0
  }
  thread
}

let useUpdatePostThreadThreadgateQueryCache = () => {
  let qc = ReactQuery.useQueryClient()
  let context = usePostThreadContext()
  React.useCallback2(threadgate => {
    if JsValue.isTruthy(context) {
      qc
      ->ReactQuery.updateQueryData(Nullable.getUnsafe(context).postThreadQueryKey, data =>
        if JsValue.isTruthy(data) {
          Nullable.make(
            ThreadQueryCacheMutation.copyWithThread(
              Nullable.getUnsafe(data),
              thread =>
                updateThreadgateRows(ThreadQueryCacheMutation.copyThread(thread), threadgate),
            ),
          )
        } else {
          Nullable.undefined
        }
      )
      ->ignore
    }
  }, (qc, context))
}

let createCacheMutator = ThreadQueryCacheMutation.createCacheMutator
let getThreadPlaceholder = ThreadQueryLookup.getThreadPlaceholder
let getThreadPlaceholderCandidates = ThreadQueryLookup.getThreadPlaceholderCandidates
let findAllPostsInQueryData = ThreadQueryLookup.findAllPostsInQueryData
let findAllProfilesInQueryData = ThreadQueryLookup.findAllProfilesInQueryData
