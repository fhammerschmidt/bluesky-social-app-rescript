module Client = RescriptAtproto.Client
module Pack = RescriptAtproto.StarterPackView

type page = {
  starterPacks: array<Pack.t<ProfileModeration.view>>,
  cursor?: string,
  hitsTotal?: float,
}

type params = {q: string, limit: float, cursor: option<string>}
type options = {query: string, enabled?: bool, maintainData?: bool, limit?: float}
let \"RQKEY_ROOT" = "starter-pack-search"
let \"RQKEY" = (query, limit) => (\"RQKEY_ROOT", query, limit)

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external search: Client.method<params, page> = "searchStarterPacksV2"

@module("#/state/queries") @scope(("STALE", "MINUTES")) external fiveMinutes: float = "FIVE"

let select = (data: ReactQuery.infiniteData<page>) => {
  let uris = Set.make()
  ObjectSpread.copyUpdate(data, () => {
    ReactQuery.pages: data.pages->Array.map(page =>
      ObjectSpread.copyUpdate(
        page,
        () => {
          starterPacks: page.starterPacks->Array.filter(
            pack => {
              let uri = Pack.uri(pack)
              if uris->Set.has(uri) {
                false
              } else {
                uris->Set.add(uri)
                true
              }
            },
          ),
        },
      )
    ),
  })
}

let useStarterPackSearch = ({query, ?enabled, ?maintainData, ?limit}: options) => {
  let client = SessionContexts.useAppviewClient()
  let limit = limit->Option.getOr(25.)
  ReactQuery.useInfiniteQuery({
    staleTime: fiveMinutes,
    queryKey: \"RQKEY"(query, Some(limit)),
    queryFn: async ({pageParam}) =>
      await client->Client.call(search, {q: query, limit, cursor: pageParam}),
    enabled: ?(enabled->Option.map(value => value && JsValue.isTruthy(query))),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    placeholderData: ?(JsValue.isTruthy(maintainData) ? Some(ReactQuery.keepPreviousData) : None),
    select,
  })
}
