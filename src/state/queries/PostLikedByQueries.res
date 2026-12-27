module Client = RescriptAtproto.Client
let \"RQKEY" = ProfileRelationCache.likesKey
let findAllProfilesInQueryData = ProfileRelationCache.findLikes

type params = {uri: string, limit: int, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getLikes: Client.method<params, ProfileRelationCache.likesPage> = "getLikes"

let useLikedByQuery = resolvedUri => {
  let client = ListQueryContext.useAppviewClient()
  let uri = resolvedUri->Option.getOr("")
  ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY"(uri),
    queryFn: async ({pageParam}) =>
      await client->Client.call(getLikes, {uri, limit: 30, cursor: pageParam}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    enabled: uri !== "",
  })
}
