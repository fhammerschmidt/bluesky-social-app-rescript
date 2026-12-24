let rqkeyRoot = "my-lists"
let \"RQKEY" = filter => [rqkeyRoot, filter]
type page = {cursor: option<string>, lists: array<RescriptAtproto.Graph.listView>}
type actorParams = {actor: string, cursor: option<string>, limit: int}
type pageParams = {cursor: option<string>, limit: int}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getLists: RescriptAtproto.Client.method<actorParams, page> = "getLists"

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getListMutes: RescriptAtproto.Client.method<pageParams, page> = "getListMutes"

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getListBlocks: RescriptAtproto.Client.method<pageParams, page> = "getListBlocks"

@get external accountDid: Nullable.t<ListQueryContext.account> => string = "did"

let toAccumulatedPage = (page: page): Accumulate.response<RescriptAtproto.Graph.listView> => {
  let cursor = page.cursor
  {?cursor, items: page.lists}
}

let useMyListsQuery = filter => {
  let {currentAccount} = ListQueryContext.useSession()
  let client = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useEnabledStaleQuery({
    staleTime: ListQueryContext.oneMinute,
    queryKey: \"RQKEY"(filter),
    queryFn: async () => {
      let promises = [Accumulate.accumulate(cursor =>
          client
          ->RescriptAtproto.Client.call(
            getLists,
            {actor: accountDid(currentAccount), cursor, limit: 50},
          )
          ->Bindings.JsPromise.thenMap(toAccumulatedPage)
        , None)]
      if filter == "all-including-subscribed" || filter == "mod" {
        promises
        ->Array.push(Accumulate.accumulate(cursor =>
            client
            ->RescriptAtproto.Client.call(getListMutes, {cursor, limit: 50})
            ->Bindings.JsPromise.thenMap(toAccumulatedPage)
          , None))
        ->ignore
        promises
        ->Array.push(Accumulate.accumulate(cursor =>
            client
            ->RescriptAtproto.Client.call(getListBlocks, {cursor, limit: 50})
            ->Bindings.JsPromise.thenMap(toAccumulatedPage)
          , None))
        ->ignore
      }
      let resultset = await Promise.all(promises)
      let lists = []
      for result of resultset {
        for list of result {
          if (
            (filter != "curate" ||
              RescriptAtproto.Graph.listPurpose(list) == "app.bsky.graph.defs#curatelist") &&
            (filter != "mod" ||
              RescriptAtproto.Graph.listPurpose(list) == "app.bsky.graph.defs#modlist") &&
            !(
              lists
              ->Array.find(l =>
                RescriptAtproto.Graph.listUri(l) == RescriptAtproto.Graph.listUri(list)
              )
              ->Option.isSome
            )
          ) {
            lists->Array.push(list)->ignore
          }
        }
      }
      lists
    },
    enabled: Bindings.JsValue.isTruthy(currentAccount),
  })
}

let invalidate = (queryClient, filter) =>
  queryClient
  ->Bindings.ReactQuery.invalidateQueries({
    queryKey: switch filter {
    | Some(filter) if Bindings.JsValue.isTruthy(filter) => \"RQKEY"(filter)
    | _ => [rqkeyRoot]
    },
  })
  ->ignore
