module Client = RescriptAtproto.Client
let \"RQKEY" = ProfileRelationCache.followsKey
let findAllProfilesInQueryData = ProfileRelationCache.findFollows

type options = {limit?: float, sort?: ProfileRelationCache.sort}
@module("#/state/queries") @scope(("STALE", "MINUTES")) external oneMinute: float = "ONE"

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getFollows: Client.method<
  ProfileRelationParams.actorParams,
  ProfileRelationCache.followsPage,
> = "getFollows"

let useProfileFollowsQuery = (did: option<string>, options: option<options>) => {
  let {?limit, ?sort} = options->Option.getOr({})
  let sort = ProfileRelationParams.useSortParam(sort)
  let client = ListQueryContext.useAppviewClient()
  let actor = did->Option.getOr("")
  let limit = switch limit {
  | Some(limit) if JsValue.isTruthy(limit) => limit
  | _ => 30.0
  }
  ReactQuery.useInfiniteQuery({
    staleTime: oneMinute,
    queryKey: \"RQKEY"(actor, sort),
    queryFn: async ({pageParam}) =>
      await client->Client.call(
        getFollows,
        ProfileRelationParams.actor(actor, limit, pageParam, sort),
      ),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    enabled: actor !== "",
  })
}
