let rqkeyRoot = "my-blocked-accounts"
let \"RQKEY" = () => [rqkeyRoot]
type page = {blocks: array<ProfileModeration.view>, cursor?: string}
type params = {limit: int, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getBlocks: RescriptAtproto.Client.method<params, page> = "getBlocks"

let useMyBlockedAccountsQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY"(),
    queryFn: async ({pageParam}) =>
      await client->RescriptAtproto.Client.call(getBlocks, {limit: 30, cursor: pageParam}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
  })
}

let findAllProfilesInQueryData = (queryClient, did) =>
  ProfileCacheTraversal.findPagedProfiles(queryClient, rqkeyRoot, did, page => page.blocks)
