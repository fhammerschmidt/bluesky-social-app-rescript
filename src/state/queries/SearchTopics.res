module Client = RescriptAtproto.Client

type topic = {value: string, postCount: float, postCountWindow: float}
type result = {topics: array<topic>}
type params = {q: option<string>, limit: option<float>}
type keyArgs = {q: string, limit: option<float>, did: Nullable.t<string>}
type options = {limit?: float, staleTime?: float, keepPreviousResults?: bool}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external searchTopics: Client.method<params, result> = "searchTopics"

@module("#/state/queries") @scope(("STALE", "MINUTES")) external oneMinute: float = "ONE"

let useSearchTopicsQuery = (q, enabled, options: option<options>) => {
  let client = SessionContexts.useAppviewClient()
  let {?limit, ?staleTime, ?keepPreviousResults} = options->Option.getOr({})
  ReactQuery.usePreviousSignalQuery({
    previousSignalKey: StructuredQueryKey.createQueryKey(
      "search-topics",
      {q, limit, did: Client.did(client)},
      None,
    ),
    previousSignalEnabled: enabled,
    previousSignalStaleTime: staleTime->Option.getOr(oneMinute),
    previousSignalRun: async ({signal}) => {
      let response = await client->Client.callWithSignal(
        searchTopics,
        {q: JsValue.isTruthy(q) ? Some(q) : None, limit},
        {signal: signal},
      )
      response.topics
    },
    previousSignalPlaceholder: ?(
      keepPreviousResults->Option.getOr(false)
        ? Some(
            (previousData, previousQuery) => {
              let previousDid = switch previousQuery {
              | Some(query) =>
                let (_, args, _) = query.ReactQuery.queryKey
                args.did
              | None => Nullable.undefined
              }
              previousDid === Client.did(client) ? previousData : None
            },
          )
        : None
    ),
  })
}
