type page = {
  list: RescriptAtproto.Graph.listView,
  items: array<RescriptAtproto.Graph.listItemView>,
  cursor: option<string>,
}

type params = {list: Nullable.t<string>, limit: float, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getList: RescriptAtproto.Client.method<params, page> = "getList"

let rqkeyRoot = "list-members"
let rqkeyRootAll = "list-members-all"
let \"RQKEY" = uri => [rqkeyRoot, uri]
let \"RQKEY_ALL" = uri => [rqkeyRootAll, uri]

let useListMembersQuery = (uri, limit) => {
  let client = ListQueryContext.useAppviewClient()
  let limit = limit->Option.getOr(30.0)
  Bindings.ReactQuery.useInfiniteQuery({
    staleTime: ListQueryContext.oneMinute,
    queryKey: \"RQKEY"(uri->Nullable.toOption->Option.getOr("")),
    queryFn: async ({pageParam}) =>
      await client->RescriptAtproto.Client.call(getList, {list: uri, limit, cursor: pageParam}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    enabled: Bindings.JsValue.isTruthy(uri),
  })
}

@module("#/lib/constants") external starterPackMaxSize: int = "STARTER_PACK_MAX_SIZE"

let fetchAllListMembers = async (client, uri) => {
  let cursor = ref(None)
  let listItems = []
  let seenCursors = Set.make()
  while true {
    let remaining = starterPackMaxSize - listItems->Array.length
    let res = await client->RescriptAtproto.Client.call(
      getList,
      {list: uri, limit: Int.toFloat(remaining < 100 ? remaining : 100), cursor: cursor.contents},
    )
    listItems->Array.pushMany(res.items->Array.slice(~start=0, ~end=remaining))
    cursor := res.cursor
    switch cursor.contents {
    | Some(value) if Bindings.JsValue.isTruthy(value) =>
      if listItems->Array.length < starterPackMaxSize && seenCursors->Set.has(value) {
        JsError.throwWithMessage("Repeated cursor while fetching list members")
      }
      seenCursors->Set.add(value)
    | _ => ()
    }
    if (
      !Bindings.JsValue.isTruthy(cursor.contents) || listItems->Array.length >= starterPackMaxSize
    ) {
      break
    }
  }
  listItems
}

let getAllListMembers = (client, uri) => fetchAllListMembers(client, Nullable.make(uri))

let useAllListMembersQuery = uri => {
  let client = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useEnabledStaleQuery({
    staleTime: ListQueryContext.oneMinute,
    queryKey: \"RQKEY_ALL"(uri->Nullable.toOption->Option.getOr("")),
    queryFn: Bindings.JsPromise.assimilatedAsync(async () => fetchAllListMembers(client, uri)),
    enabled: Bindings.JsValue.isTruthy(uri),
  })
}

type invalidateProps = {queryClient: Bindings.ReactQuery.client, uri: string}

let invalidateListMembersQuery = async ({queryClient, uri}: invalidateProps) => {
  let _ = await Promise.all([
    queryClient->Bindings.ReactQuery.invalidateQueries({queryKey: \"RQKEY"(uri)}),
    queryClient->Bindings.ReactQuery.invalidateQueries({queryKey: \"RQKEY_ALL"(uri)}),
  ])
}

@get
external cachedPages: Bindings.ReactQuery.infiniteData<page> => Nullable.t<array<page>> = "pages"

let matchingItems = (items, did) =>
  LazyIterator.fromArray(items)->LazyIterator.filterMap(item => {
    let subject = Bindings.ProfileModeration.listItemSubjectProfile(item)
    Bindings.ProfileModeration.did(subject) == did ? Some(subject) : None
  })

let matchingPage = (page: page, did) =>
  LazyIterator.concatenate([
    () => {
      let creator = Bindings.ProfileModeration.listCreatorProfile(page.list)
      LazyIterator.fromArray(Bindings.ProfileModeration.did(creator) == did ? [creator] : [])
    },
    () => matchingItems(page.items, did),
  ])

let findAllProfilesInQueryData = (queryClient, did) =>
  // The sole app consumer uses yield* and consumes the complete iterable.
  // Read each cache family only when the iterator reaches it, matching the
  // original JS generator's lazy query/page/item traversal.
  LazyIterator.concatenate([
    () => {
      let queries: array<(
        Bindings.ReactQuery.queryKey,
        Nullable.t<Bindings.ReactQuery.infiniteData<page>>,
      )> =
        queryClient->Bindings.ReactQuery.getQueriesData({queryKey: [rqkeyRoot]})
      LazyIterator.fromArray(queries)->LazyIterator.flatMap(((_, data)) =>
        switch data {
        | Nullable.Value(data) =>
          switch cachedPages(data) {
          | Nullable.Value(pages) if Bindings.JsValue.isTruthy(pages) =>
            LazyIterator.fromArray(pages)->LazyIterator.flatMap(page => matchingPage(page, did))
          | _ => LazyIterator.fromArray([])
          }
        | _ => LazyIterator.fromArray([])
        }
      )
    },
    () => {
      let queries: array<(
        Bindings.ReactQuery.queryKey,
        Nullable.t<array<RescriptAtproto.Graph.listItemView>>,
      )> =
        queryClient->Bindings.ReactQuery.getQueriesData({queryKey: [rqkeyRootAll]})
      LazyIterator.fromArray(queries)->LazyIterator.flatMap(((_, data)) =>
        switch data {
        | Nullable.Value(items) if Bindings.JsValue.isTruthy(items) => matchingItems(items, did)
        | _ => LazyIterator.fromArray([])
        }
      )
    },
  ])->LazyIterator.iterable
