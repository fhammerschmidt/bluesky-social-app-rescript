module Policy = ActorAutocompletePolicy
module Client = RescriptAtproto.Client

type input = {query: string, limit?: float}
let root = "actor-autocomplete"
let \"RQKEY" = prefix => (root, prefix)

let useActorAutocompleteQuery = (prefix, maintainData, limit) => {
  let moderationOpts = ModerationOptions.useModerationOpts()
  let client = SessionContexts.useAppviewClient()
  let prefix = Policy.normalizedPrefix(prefix)
  ReactQuery.useSelectedPreviousStaleQuery({
    selectedPreviousStaleTime: QueryTiming.oneMinute,
    selectedPreviousKey: \"RQKEY"(prefix),
    selectedPreviousRun: async () => {
      if JsValue.isTruthy(prefix) {
        let data = await client->Client.call(
          Policy.search,
          {q: prefix, limit: JsValue.isTruthy(limit) ? limit->Option.getUnsafe : 8.},
        )
        Policy.actorsOf(data)
      } else {
        []
      }
    },
    selectedPreviousSelect: React.useCallback2(
      data =>
        Policy.computeSuggestions(
          data,
          prefix,
          moderationOpts->Option.getOr(Policy.defaultModerationOpts),
        ),
      (prefix, moderationOpts),
    ),
    selectedPreviousPlaceholder: ?(
      JsValue.isTruthy(maintainData) ? Some(ReactQuery.keepLatestData) : None
    ),
  })
}

type logger
type failure = {message: JsPromise.reason}
@module("#/logger") external logger: logger = "logger"
@send external logError: (logger, string, failure) => unit = "error"

let logFailure = reason =>
  logError(logger, "useActorSearch: searchActorsTypeahead failed", {message: reason})

let useActorAutocompleteFn = () => {
  let queryClient = ReactQuery.useQueryClient()
  let moderationOpts = ModerationOptions.useModerationOpts()
  let client = SessionContexts.useAppviewClient()
  React.useCallback3(async ({query: rawQuery, ?limit}: input) => {
    let query = rawQuery->String.toLowerCase
    let limit = limit->Option.getOr(8.)
    let searched = if JsValue.isTruthy(query) {
      switch NativeControl.tryCatchSync(
        () => Some(
          queryClient->ReactQuery.fetchStaleQuery({
            staleTime: QueryTiming.oneMinute,
            queryKey: \"RQKEY"(query),
            queryFn: () => client->Client.call(Policy.search, {q: query, limit}),
          }),
        ),
        reason => {
          logFailure(reason)
          None
        },
      ) {
      | Some(pending) =>
        let data = await pending->JsPromise.catchToOption(logFailure)
        data->Option.map(Policy.actorsOf)->Option.getOr([])
      | None => []
      }
    } else {
      []
    }
    Policy.computeSuggestions(
      searched,
      query,
      moderationOpts->Option.getOr(Policy.defaultModerationOpts),
    )
  }, (queryClient, moderationOpts, client))
}
