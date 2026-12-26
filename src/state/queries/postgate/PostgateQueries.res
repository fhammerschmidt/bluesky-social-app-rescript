type record = PostgatePolicy.record
type queryInput = {postUri: string}
@get external queryPostUri: queryInput => string = "postUri"
@module("#/state/queries") @scope(("STALE", "SECONDS")) external thirtySeconds: float = "THIRTY"

let createPostgateQueryKey = postUri => ["postgate-record", postUri]

let nullWhenAbsent = value =>
  switch value {
  | Nullable.Value(value) => Null.Value(value)
  | _ => Null.null
  }

// Match original production allocation groups, not a separately cached queryFn.
let usePostgateQuery =
  @directive("'use no memo'") (input: queryInput) => {
    let postUri = queryPostUri(input)
    let pdsClient = ListQueryContext.usePdsClient()
    let queryKey = React.useMemo1(() => createPostgateQueryKey(postUri), [postUri])
    let options = React.useMemo3(() => {
      ReactQuery.staleTime: thirtySeconds,
      queryKey,
      queryFn: async () =>
        await PostgateRecordApi.getPostgateRecord({pdsClient, postUri})->JsPromise.thenMap(
          nullWhenAbsent,
        ),
    }, (pdsClient, postUri, queryKey))
    ReactQuery.useStaleQuery(options)
  }

type writeInput = {postUri: string, postgate: record}
@get external writePostUri: writeInput => string = "postUri"
@get external writeRecord: writeInput => record = "postgate"

let useWritePostgateMutation =
  @directive("'use no memo'") () => {
    let pdsClient = ListQueryContext.usePdsClient()
    let queryClient = ReactQuery.useQueryClient()
    let mutationFn = React.useCallback1(
      JsPromise.assimilatedAsync(async input => {
        let postUri = writePostUri(input)
        let postgate = writeRecord(input)
        PostgateRecordApi.writePostgateRecord({pdsClient, postUri, postgate})
      }),
      [pdsClient],
    )
    let options = React.useMemo2((): ReactQuery.successMutationOptions<writeInput, unit> => {
      mutationFn,
      onSuccess: (_, input) =>
        ReactQuery.invalidateQueries(
          queryClient,
          {queryKey: createPostgateQueryKey(writePostUri(input))},
        )->ignore,
    }, (queryClient, mutationFn))
    ReactQuery.useSuccessMutation(options)
  }

type toggleInput = {postUri: string, action: [#enable | #disable]}
@get external togglePostUri: toggleInput => string = "postUri"
@get external toggleAction: toggleInput => string = "action"
@module("#/env") external isWeb: bool = "IS_WEB"

let enabledRecord = prev => {
  if isWeb {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, prev)
    JsObject.defineProperty(
      copy,
      JsObject.String("embeddingRules"),
      {value: JsValue.toUnknown([]), enumerable: true, configurable: true, writable: true},
    )->ignore
    copy
  } else {
    JsObject.copyWithOverrides(prev, {"embeddingRules": []})
  }
}

let disableRule = () => dict{"$type": JsValue.toUnknown("app.bsky.feed.postgate#disableRule")}

let useToggleQuotepostEnabledMutation =
  @directive("'use no memo'") () => {
    let pdsClient = ListQueryContext.usePdsClient()
    let options = React.useMemo1((): ReactQuery.mutationWithVariables<toggleInput, unit> => {
      mutationFn: async input => {
        let postUri = togglePostUri(input)
        let action = toggleAction(input)
        let _ = await PostgateRecordApi.upsertPostgate({pdsClient, postUri}, async prev => {
          if JsValue.isTruthy(prev) {
            let prev = Nullable.getUnsafe(prev)
            switch action {
            | "disable" =>
              Nullable.make(
                PostgatePolicy.mergePostgateRecords(prev, {embeddingRules: [disableRule()]}),
              )
            | "enable" => Nullable.make(enabledRecord(prev))
            | _ => Nullable.undefined
            }
          } else if action === "disable" {
            Nullable.make(
              PostgatePolicy.createPostgateRecord({
                post: postUri,
                embeddingRules: Some([disableRule()]),
              }),
            )
          } else {
            Nullable.undefined
          }
        })
      },
    }, [pdsClient])
    ReactQuery.useMutationWithVariables(options)
  }
