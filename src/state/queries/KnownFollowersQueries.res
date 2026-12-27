module Client = RescriptAtproto.Client
let \"RQKEY" = ProfileRelationCache.knownFollowersKey
let findAllProfilesInQueryData = ProfileRelationCache.findKnownFollowers

type params = {actor: option<string>, limit: int, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getKnownFollowers: Client.method<params, ProfileRelationCache.followersPage> =
  "getKnownFollowers"

let useProfileKnownFollowersQuery = did => {
  let client = ListQueryContext.useAppviewClient()
  let actor = did->Option.getOr("")
  ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY"(actor),
    queryFn: async ({pageParam}) =>
      await client->Client.call(getKnownFollowers, {actor: did, limit: 50, cursor: pageParam}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    enabled: actor !== "",
  })
}
