type record = ThreadgatePolicy.record
type view = PostPresentationUi.threadgateView
type recordOptions = {postUri: Nullable.t<string>, initialData: Nullable.t<record>}
type viewOptions = {postUri: Nullable.t<string>, initialData: Nullable.t<view>}

@get external recordPostUri: recordOptions => Nullable.t<string> = "postUri"
@get external recordInitialData: recordOptions => Nullable.t<record> = "initialData"
@get external viewPostUri: viewOptions => Nullable.t<string> = "postUri"
@get external viewInitialData: viewOptions => Nullable.t<view> = "initialData"

let threadgateRecordQueryKeyRoot = "threadgate-record"
let createThreadgateRecordQueryKey = uri => [threadgateRecordQueryKeyRoot, uri]

// Preserve the production source hooks' option-level callback identity.
// The React Compiler otherwise splits these closures into finer cache groups.
let useThreadgateRecordQuery =
  @directive("'use no memo'") (options: option<recordOptions>) => {
    let postUri = switch options {
    | Some(options) => recordPostUri(options)
    | None => Nullable.undefined
    }
    let initialData = switch options {
    | Some(options) => recordInitialData(options)
    | None => Nullable.undefined
    }
    let pdsClient = ListQueryContext.usePdsClient()
    let enabled = JsValue.isTruthy(postUri)
    let keyUri = enabled ? Nullable.getUnsafe(postUri) : ""
    let queryKey = React.useMemo1(() => createThreadgateRecordQueryKey(keyUri), [keyUri])
    let queryOptions = React.useMemo5(() => {
      ReactQuery.enabled,
      queryKey,
      placeholderData: initialData,
      staleTime: ListQueryContext.oneMinute,
      queryFn: JsPromise.assimilatedAsync(async () =>
        ThreadgateRecordApi.getThreadgateRecord({
          pdsClient,
          postUri: Nullable.getUnsafe(postUri),
        })
      ),
    }, (initialData, pdsClient, postUri, enabled, queryKey))
    ReactQuery.useNullablePlaceholderQuery(queryOptions)
  }

let threadgateViewQueryKeyRoot = "threadgate-view"
let createThreadgateViewQueryKey = uri => [threadgateViewQueryKeyRoot, uri]

type getPostInput = {uri: Nullable.t<string>}

@module("#/state/queries/post")
external useGetPost: unit => getPostInput => promise<RescriptAtproto.PostView.t> = "useGetPost"

let useThreadgateViewQuery =
  @directive("'use no memo'") (options: option<viewOptions>) => {
    let postUri = switch options {
    | Some(options) => viewPostUri(options)
    | None => Nullable.undefined
    }
    let initialData = switch options {
    | Some(options) => viewInitialData(options)
    | None => Nullable.undefined
    }
    let getPost = useGetPost()
    let enabled = JsValue.isTruthy(postUri)
    let keyUri = enabled ? Nullable.getUnsafe(postUri) : ""
    let queryKey = React.useMemo1(() => createThreadgateViewQueryKey(keyUri), [keyUri])
    let queryOptions = React.useMemo5(() => {
      ReactQuery.enabled,
      queryKey,
      placeholderData: initialData,
      staleTime: ListQueryContext.oneMinute,
      queryFn: async () => {
        let post = await getPost({uri: postUri})
        switch PostPresentationUi.threadgate(post) {
        | Nullable.Value(threadgate) => Null.Value(threadgate)
        | _ => Null.null
        }
      },
    }, (getPost, initialData, postUri, enabled, queryKey))
    ReactQuery.useNullablePlaceholderQuery(queryOptions)
  }

type allowInput = {postUri: string, allow: array<ThreadgateTypes.setting>}
@get external allowPostUri: allowInput => string = "postUri"
@get external allowSettings: allowInput => array<ThreadgateTypes.setting> = "allow"

@module("#/lib/async/retry")
external retryDelayed: (int, JsPromise.reason => bool, unit => promise<'a>, float) => promise<'a> =
  "retry"

let useSetThreadgateAllowMutation =
  @directive("'use no memo'") () => {
    let pdsClient = ListQueryContext.usePdsClient()
    let queryClient = ReactQuery.useQueryClient()
    let getPost = useGetPost()
    let updatePostThreadThreadgate = QueryCache.useUpdatePostThreadThreadgateQueryCache()
    let mutationFn = React.useCallback1(
      JsPromise.assimilatedAsync(async input => {
        let postUri = allowPostUri(input)
        let allow = allowSettings(input)
        ThreadgateRecordApi.updateAllowFor(pdsClient, postUri, allow)
      }),
      [pdsClient],
    )
    let mutationOptions = React.useMemo4(() => {
      ReactQuery.mutationFn,
      onSuccess: async (_, input) => {
        let postUri = allowPostUri(input)
        let allow = allowSettings(input)
        let data = await retryDelayed(
          5,
          _ => true,
          async () => {
            let post = await getPost({uri: Nullable.make(postUri)})
            let threadgate = PostPresentationUi.threadgate(post)
            if !JsValue.isTruthy(threadgate) {
              JsExn.throw(
                JsError.make(
                  "useSetThreadgateAllowMutation: could not fetch threadgate, appview may not be ready yet",
                ),
              )
            }
            let fetchedSettings = ThreadgatePolicy.threadgateViewToAllowUISetting(threadgate)
            if (
              JsObject.stringify(JsValue.toUnknown(fetchedSettings)) !==
                JsObject.stringify(JsValue.toUnknown(allow))
            ) {
              JsExn.throw(JsError.make("useSetThreadgateAllowMutation: appview isn't ready yet"))
            }
            Nullable.make(Nullable.getUnsafe(threadgate))
          },
          1000.0,
        )->JsPromise.catchMap(_ => Nullable.undefined)
        if JsValue.isTruthy(data) {
          updatePostThreadThreadgate(Nullable.getUnsafe(data))
        }
        ReactQuery.invalidateQueries(
          queryClient,
          {queryKey: [threadgateRecordQueryKeyRoot]},
        )->ignore
        ReactQuery.invalidateQueries(queryClient, {queryKey: [threadgateViewQueryKeyRoot]})->ignore
      },
    }, (getPost, queryClient, mutationFn, updatePostThreadThreadgate))
    ReactQuery.useAsyncSuccessMutation(mutationOptions)
  }

type visibilityInput = {postUri: string, replyUri: string, action: [#hide | #show]}
@get external visibilityPostUri: visibilityInput => string = "postUri"
@get external visibilityReplyUri: visibilityInput => string = "replyUri"
@get external visibilityAction: visibilityInput => string = "action"

type hiddenRepliesApi

@module("#/state/threadgate-hidden-replies")
external useThreadgateHiddenReplyUrisAPI: unit => hiddenRepliesApi =
  "useThreadgateHiddenReplyUrisAPI"

@send external addHiddenReplyUri: (hiddenRepliesApi, string) => unknown = "addHiddenReplyUri"
@send external removeHiddenReplyUri: (hiddenRepliesApi, string) => unknown = "removeHiddenReplyUri"

let useToggleReplyVisibilityMutation =
  @directive("'use no memo'") () => {
    let pdsClient = ListQueryContext.usePdsClient()
    let queryClient = ReactQuery.useQueryClient()
    let hiddenReplies = useThreadgateHiddenReplyUrisAPI()
    let mutationFn = React.useCallback2(async input => {
      let postUri = visibilityPostUri(input)
      let replyUri = visibilityReplyUri(input)
      let action = visibilityAction(input)
      switch action {
      | "hide" => addHiddenReplyUri(hiddenReplies, replyUri)->ignore
      | "show" => removeHiddenReplyUri(hiddenReplies, replyUri)->ignore
      | _ => ()
      }
      await ThreadgateRecordApi.upsertThreadgate({pdsClient, postUri}, async prev =>
        if JsValue.isTruthy(prev) {
          switch action {
          | "hide" =>
            Nullable.make(
              ThreadgatePolicy.mergeThreadgateRecords(
                Null.getUnsafe(prev),
                {
                  allow: None,
                  hiddenReplies: Some([replyUri]),
                },
              ),
            )
          | "show" =>
            Nullable.make(
              ThreadgateRecordApi.withHiddenReplyRemoved(Null.getUnsafe(prev), replyUri),
            )
          | _ => Nullable.undefined
          }
        } else {
          switch action {
          | "hide" =>
            Nullable.make(
              ThreadgatePolicy.createThreadgateRecord({
                post: Some(postUri),
                allow: None,
                hiddenReplies: Some([replyUri]),
              }),
            )
          | _ => Nullable.undefined
          }
        }
      )
    }, (hiddenReplies, pdsClient))
    let mutationOptions = React.useMemo3(() => {
      ReactQuery.mutationFn,
      onSuccess: () =>
        ReactQuery.invalidateQueries(
          queryClient,
          {queryKey: [threadgateRecordQueryKeyRoot]},
        )->ignore,
      onError: (_, input) => {
        let replyUri = visibilityReplyUri(input)
        switch visibilityAction(input) {
        | "hide" => removeHiddenReplyUri(hiddenReplies, replyUri)->ignore
        | "show" => addHiddenReplyUri(hiddenReplies, replyUri)->ignore
        | _ => ()
        }
      },
    }, (hiddenReplies, queryClient, mutationFn))
    ReactQuery.useVariableSuccessErrorMutation(mutationOptions)
  }

let createThreadgateRecord = ThreadgatePolicy.createThreadgateRecord
let mergeThreadgateRecords = ThreadgatePolicy.mergeThreadgateRecords
let threadgateAllowUISettingToAllowRecordValue = ThreadgatePolicy.threadgateAllowUISettingToAllowRecordValue
let threadgateRecordToAllowUISetting = ThreadgatePolicy.threadgateRecordToAllowUISetting
let threadgateViewToAllowUISetting = ThreadgatePolicy.threadgateViewToAllowUISetting
let \"MAX_HIDDEN_REPLIES" = ThreadgateRecordApi.\"MAX_HIDDEN_REPLIES"
let getThreadgateRecord = ThreadgateRecordApi.getThreadgateRecord
let writeThreadgateRecord = ThreadgateRecordApi.writeThreadgateRecord
let upsertThreadgate = ThreadgateRecordApi.upsertThreadgate
let updateThreadgateAllow = ThreadgateRecordApi.updateThreadgateAllow
let validateThreadgateRecordOrThrow = ThreadgateRecordApi.validateThreadgateRecordOrThrow

type errorConstructor = JsObject.constructor<option<string>, JsError.t>

@module("./threadgate/ThreadgateErrors")
external maxHiddenErrorClass: errorConstructor = "MaxHiddenRepliesError"

@module("./threadgate/ThreadgateErrors")
external invalidSettingsErrorClass: errorConstructor = "InvalidInteractionSettingsError"

let \"MaxHiddenRepliesError" = maxHiddenErrorClass
let \"InvalidInteractionSettingsError" = invalidSettingsErrorClass
