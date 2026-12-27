let rqkeyRoot = "my-muted-accounts"
let \"RQKEY" = () => [rqkeyRoot]
type page = {mutes: array<ProfileModeration.view>, cursor?: string}
type params = {limit: int, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getMutes: RescriptAtproto.Client.method<params, page> = "getMutes"

let useMyMutedAccountsQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY"(),
    queryFn: async ({pageParam}) =>
      await client->RescriptAtproto.Client.call(getMutes, {limit: 30, cursor: pageParam}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
  })
}

let findAllProfilesInQueryData = (queryClient, did) =>
  ProfileCacheTraversal.findPagedProfiles(queryClient, rqkeyRoot, did, page => page.mutes)
