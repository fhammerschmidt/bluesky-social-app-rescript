module Client = RescriptAtproto.Client
let \"RQKEY" = ProfileRelationCache.followersKey
let findAllProfilesInQueryData = ProfileRelationCache.findFollowers

type options = {sort?: ProfileRelationCache.sort}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getFollowers: Client.method<
  ProfileRelationParams.actorParams,
  ProfileRelationCache.followersPage,
> = "getFollowers"

let useProfileFollowersQuery = (did: option<string>, options: option<options>) => {
  let {?sort} = options->Option.getOr({})
  let sort = ProfileRelationParams.useSortParam(sort)
  let client = ListQueryContext.useAppviewClient()
  let actor = did->Option.getOr("")
  ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY"(actor, sort),
    queryFn: async ({pageParam}) =>
      await client->Client.call(
        getFollowers,
        ProfileRelationParams.actor(actor, 30.0, pageParam, sort),
      ),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    enabled: actor !== "",
  })
}
