type pack = RescriptAtproto.StarterPackView.t<Bindings.ProfileModeration.view>
type page = {starterPacks: array<pack>, cursor: option<string>}
type membershipEntry = {starterPack: pack, listItem: Nullable.t<RescriptAtproto.Graph.listItemView>}
type membershipPage = {starterPacksWithMembership: array<membershipEntry>, cursor: option<string>}
let \"RQKEY_ROOT" = "actor-starter-packs"
let \"RQKEY_WITH_MEMBERSHIP_ROOT" = "actor-starter-packs-with-membership"
let \"RQKEY" = did => (\"RQKEY_ROOT", did)
let \"RQKEY_WITH_MEMBERSHIP" = did => (\"RQKEY_WITH_MEMBERSHIP_ROOT", did)
type queryProps = {did: option<string>, enabled: option<bool>}
type params = {actor: option<string>, limit: int, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getActorStarterPacks: RescriptAtproto.Client.method<params, page> = "getActorStarterPacks"

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getStarterPacksWithMembership: RescriptAtproto.Client.method<params, membershipPage> =
  "getStarterPacksWithMembership"

let useActorStarterPacksQuery = ({did, enabled}: queryProps) => {
  let client = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY"(did),
    queryFn: async ({pageParam}) =>
      await client->RescriptAtproto.Client.call(
        getActorStarterPacks,
        {actor: did, limit: 10, cursor: pageParam},
      ),
    enabled: Bindings.JsValue.isTruthy(did) && enabled->Option.getOr(true),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
  })
}

let useActorStarterPacksWithMembershipsQuery = ({did, enabled}: queryProps) => {
  let client = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY_WITH_MEMBERSHIP"(did),
    queryFn: async ({pageParam}) =>
      await client->RescriptAtproto.Client.call(
        getStarterPacksWithMembership,
        {actor: did, limit: 10, cursor: pageParam},
      ),
    enabled: Bindings.JsValue.isTruthy(did) && enabled->Option.getOr(true),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
  })
}

type invalidateProps = {queryClient: Bindings.ReactQuery.client, did: string}

let invalidateActorStarterPacksQuery = async ({queryClient, did}: invalidateProps) => {
  let _ = await queryClient->Bindings.ReactQuery.invalidateQueries({queryKey: \"RQKEY"(Some(did))})
}

let invalidateActorStarterPacksWithMembershipQuery = async (
  {queryClient, did}: invalidateProps,
) => {
  let _ = await queryClient->Bindings.ReactQuery.invalidateQueries({
    queryKey: \"RQKEY_WITH_MEMBERSHIP"(Some(did)),
  })
}
