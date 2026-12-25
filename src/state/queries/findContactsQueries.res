module Query = Bindings.ReactQuery
module Client = RescriptAtproto.Client
module Profile = Bindings.ProfileModeration
let rqKeyRoot = "find-contacts"
let findContactsStatusQueryKey = [rqKeyRoot, "sync-status"]
let findContactsGetMatchesQueryKey = [rqKeyRoot, "matches"]
type syncStatus = {syncedAt: string, matchesCount: int}
type status = {syncStatus: Nullable.t<syncStatus>}
type matchesPage = {cursor: option<string>, matches: array<Profile.view>}
type getMatchesInput = {limit?: int, cursor: option<string>}
type matchedContact = {profile: Profile.view, contact?: Bindings.ExpoContacts.contact}

@module("#/lexicons") @scope(("app", "bsky", "contact"))
external getSyncStatus: Client.method<dict<unknown>, status> = "getSyncStatus"

@module("#/lexicons") @scope(("app", "bsky", "contact"))
external getMatches: Client.method<getMatchesInput, matchesPage> = "getMatches"

@module("#/state/queries") @scope(("STALE", "SECONDS")) external thirtySeconds: float = "THIRTY"

let useContactsSyncStatusQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  Query.useStaleQuery({
    queryKey: findContactsStatusQueryKey,
    queryFn: async () => await Client.call(client, getSyncStatus, dict{}),
    staleTime: thirtySeconds,
  })
}

let useContactsMatchesQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  Query.useInfiniteQuery({
    queryKey: findContactsGetMatchesQueryKey,
    queryFn: async ({pageParam}) => await Client.call(client, getMatches, {cursor: pageParam}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    staleTime: ListQueryContext.oneMinute,
  })
}

module OpenCache: {
  let remove: (Query.infiniteData<matchesPage>, string) => Query.infiniteData<matchesPage>
} = {
  // Preserve the exact open cache objects, symbols/getters and only replace the known fields.
  external view: 'a => dict<unknown> = "%identity"
  external asPage: dict<unknown> => matchesPage = "%identity"
  external asData: dict<unknown> => Query.infiniteData<matchesPage> = "%identity"

  let remove = (old: Query.infiniteData<matchesPage>, did) =>
    asData(
      dict{
        ...view(old),
        "pages": Bindings.JsValue.toUnknown(
          old.pages->Array.map(page =>
            asPage(
              dict{
                ...view(page),
                "matches": Bindings.JsValue.toUnknown(
                  page.matches->Array.filter(match => Profile.did(match) != did),
                ),
              },
            )
          ),
        ),
      },
    )
}

let optimisticRemoveMatch = (queryClient, did) => {
  Query.updateQueryData(queryClient, findContactsGetMatchesQueryKey, old =>
    switch old {
    | Nullable.Value(old) if Bindings.JsValue.isTruthy(old) =>
      Nullable.make(OpenCache.remove(old, did))
    | _ => old
    }
  )->ignore
}

@unboxed type passthroughKey = Prefix(string) | Dids(array<string>)

let findContactsMatchesPassthroughQueryKey = dids => [
  Prefix(rqKeyRoot),
  Prefix("passthrough"),
  Dids(dids),
]

let useMatchesPassthroughQuery = matches => {
  let dids = matches->Array.map(m => Profile.did(m.profile))
  let query = Query.useSyncQuery({
    queryKey: findContactsMatchesPassthroughQueryKey(dids),
    queryFn: () => matches,
  })
  Query.fullData(query)->Option.getOr(matches)
}

let findAllProfilesInQueryData = (queryClient, did) =>
  LazyIterator.concatenate([
    () => {
      let queries: array<(
        Query.queryKey,
        Nullable.t<Query.infiniteData<matchesPage>>,
      )> = Query.getQueriesData(queryClient, {queryKey: findContactsGetMatchesQueryKey})
      LazyIterator.fromArray(queries)->LazyIterator.flatMap(((_, data)) =>
        switch data {
        | Nullable.Value(data) =>
          switch Query.optionalInfinitePages(data) {
          | Some(pages) if Bindings.JsValue.isTruthy(pages) =>
            LazyIterator.fromArray(pages)->LazyIterator.flatMap(page =>
              LazyIterator.fromArray(page.matches)->LazyIterator.filterMap(
                match => Profile.did(match) == did ? Some(match) : None,
              )
            )
          | _ => LazyIterator.fromArray([])
          }
        | _ => LazyIterator.fromArray([])
        }
      )
    },
    () => {
      let queries: array<(
        Query.queryKey,
        Nullable.t<array<matchedContact>>,
      )> = Query.getQueriesData(queryClient, {queryKey: [rqKeyRoot, "passthrough"]})
      LazyIterator.fromArray(queries)->LazyIterator.flatMap(((_, data)) =>
        switch data {
        | Nullable.Value(data) if Bindings.JsValue.isTruthy(data) =>
          LazyIterator.fromArray(data)->LazyIterator.filterMap(match =>
            Profile.did(match.profile) == did ? Some(match.profile) : None
          )
        | _ => LazyIterator.fromArray([])
        }
      )
    },
  ])->LazyIterator.iterable
