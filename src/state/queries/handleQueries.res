module Query = Bindings.ReactQuery
module Client = RescriptAtproto.Client
let handleQueryKeyRoot = "handle"
let fetchHandleQueryKey = handleOrDid => [handleQueryKeyRoot, handleOrDid]
let didQueryKeyRoot = "did"
let fetchDidQueryKey = handleOrDid => [didQueryKeyRoot, handleOrDid]
type actorInput = {actor: string}
type handleInput = {handle: string}
type resolved = {did: string}
type options = {onSuccess?: string => unit}
@get @return(nullable) external getOnSuccess: options => option<string => unit> = "onSuccess"

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external getProfile: Client.method<actorInput, Bindings.ProfileModeration.view> = "getProfile"

@module("#/lexicons") @scope(("com", "atproto", "identity"))
external updateHandle: Client.method<handleInput, unit> = "updateHandle"

@module("#/lexicons") @scope(("com", "atproto", "identity"))
external resolveHandle: Client.method<handleInput, resolved> = "resolveHandle"

@module("#/state/queries") @scope(("STALE", "MINUTES")) external fiveMinutes: float = "FIVE"
@module("#/state/queries") @scope("STALE") external infinity: float = "INFINITY"

let useFetchHandle = () => {
  let queryClient = Query.useQueryClient()
  let client = ListQueryContext.useAppviewClient()
  React.useCallback2(async handleOrDid =>
    if String.startsWith(handleOrDid, "did:") {
      let data = await Query.fetchStaleQuery(
        queryClient,
        {
          staleTime: fiveMinutes,
          queryKey: fetchHandleQueryKey(handleOrDid),
          queryFn: () => Client.call(client, getProfile, {actor: handleOrDid}),
        },
      )
      Bindings.ProfileModeration.handle(data)
    } else {
      handleOrDid
    }
  , (queryClient, client))
}

let useUpdateHandleMutation = (options: Nullable.t<options>) => {
  let queryClient = Query.useQueryClient()
  let client = ListQueryContext.usePdsClient()
  Query.useSuccessMutation({
    mutationFn: async ({handle}: handleInput) => {
      await Client.call(client, updateHandle, {handle: handle})
      ()
    },
    onSuccess: (_, vars) => {
      switch options {
      | Nullable.Value(options) =>
        options
        ->getOnSuccess
        ->Option.forEach(f => Bindings.JsValue.applyOne(f, options, [vars.handle])->ignore)
      | _ => ()
      }
      Query.invalidateQueries(queryClient, {queryKey: fetchHandleQueryKey(vars.handle)})->ignore
    },
  })
}

let useFetchDid = () => {
  let queryClient = Query.useQueryClient()
  let client = ListQueryContext.useAppviewClient()
  React.useCallback2(
    Bindings.JsPromise.assimilatedAsync(async handleOrDid =>
      Query.fetchStaleQuery(
        queryClient,
        {
          staleTime: infinity,
          queryKey: fetchDidQueryKey(handleOrDid),
          queryFn: async () =>
            if !String.startsWith(handleOrDid, "did:") {
              let data = await Client.call(client, resolveHandle, {handle: handleOrDid})
              data.did
            } else {
              handleOrDid
            },
        },
      )
    ),
    (queryClient, client),
  )
}
