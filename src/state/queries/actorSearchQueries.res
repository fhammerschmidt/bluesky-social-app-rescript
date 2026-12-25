type profile = ProfileModeration.view
type page = {actors: array<profile>, cursor?: string}
let \"RQKEY_ROOT" = "actor-search"
let \"RQKEY" = (query, limit) => (\"RQKEY_ROOT", query, limit)
type searchParams = {q: string, limit: float, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external searchActors: RescriptAtproto.Client.method<searchParams, page> = "searchActors"

type options = {query: string, enabled?: bool, maintainData?: bool, limit?: float}
external dataFields: ReactQuery.infiniteData<page> => dict<unknown> = "%identity"
external dataFromFields: dict<unknown> => ReactQuery.infiniteData<page> = "%identity"

let select = (data: ReactQuery.infiniteData<page>) => {
  let dids = Set.make()
  dataFromFields(
    dict{
      ...dataFields(data),
      "pages": JsValue.toUnknown(
        data.pages->Array.map((page): page => {
          actors: page.actors->Array.filter(actor => {
            let did = ProfileModeration.did(actor)
            if dids->Set.has(did) {
              false
            } else {
              dids->Set.add(did)
              true
            }
          }),
        }),
      ),
    },
  )
}

@module("#/state/queries") @scope(("STALE", "MINUTES")) external fiveMinutes: float = "FIVE"

let useActorSearch = ({query, ?enabled, ?maintainData, ?limit}: options) => {
  let client = ListQueryContext.useAppviewClient()
  let limit = limit->Option.getOr(25.0)
  ReactQuery.useInfiniteQuery({
    staleTime: fiveMinutes,
    queryKey: \"RQKEY"(query, Some(limit)),
    queryFn: async ({pageParam}) =>
      await client->RescriptAtproto.Client.call(searchActors, {q: query, limit, cursor: pageParam}),
    enabled: ?(enabled->Option.map(value => value && JsValue.isTruthy(query))),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    placeholderData: ?(JsValue.isTruthy(maintainData) ? Some(ReactQuery.keepPreviousData) : None),
    select,
  })
}

let findAllProfilesInQueryData = (queryClient, did) =>
  LazyIterator.concatenate([
    () => {
      let queries: array<(ReactQuery.queryKey, Nullable.t<ReactQuery.infiniteData<page>>)> =
        queryClient->ReactQuery.getQueriesData({queryKey: [\"RQKEY_ROOT"]})
      LazyIterator.fromArray(queries)->LazyIterator.flatMap(((_, data)) =>
        switch data {
        | Nullable.Value(data) =>
          // The original generator eagerly flattens each cache entry, but reads the
          // entry only when iteration reaches it.
          LazyIterator.fromArray(
            data.pages->Array.flatMap(page => page.actors),
          )->LazyIterator.filterMap(actor =>
            ProfileModeration.did(actor) == did ? Some(actor) : None
          )
        | _ => LazyIterator.fromArray([])
        }
      )
    },
  ])->LazyIterator.iterable
