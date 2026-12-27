module Client = RescriptAtproto.Client
let \"RQKEY" = ProfileRelationCache.repostsKey
let findAllProfilesInQueryData = ProfileRelationCache.findReposts

type params = {uri: string, limit: int, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getRepostedBy: Client.method<params, ProfileRelationCache.repostsPage> = "getRepostedBy"

let usePostRepostedByQuery = resolvedUri => {
  let client = ListQueryContext.useAppviewClient()
  let uri = resolvedUri->Option.getOr("")
  ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY"(uri),
    queryFn: async ({pageParam}) =>
      await client->Client.call(getRepostedBy, {uri, limit: 30, cursor: pageParam}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    enabled: uri !== "",
  })
}
