type page
@get external pageLists: page => array<RescriptAtproto.Graph.listView> = "lists"
@get external pageCursor: page => option<string> = "cursor"
external pageFields: page => dict<unknown> = "%identity"
external pageFromFields: dict<unknown> => page = "%identity"
external dataFields: Bindings.ReactQuery.infiniteData<page> => dict<unknown> = "%identity"
external dataFromFields: dict<unknown> => Bindings.ReactQuery.infiniteData<page> = "%identity"
let \"RQKEY_ROOT" = "profile-lists"
let \"RQKEY" = did => [\"RQKEY_ROOT", did]
type params = {actor: string, limit: int, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getLists: RescriptAtproto.Client.method<params, page> = "getLists"

type options = {enabled: option<bool>}

let useProfileListsQuery = (did, options: Nullable.t<options>) => {
  let moderationOpts = ListQueryContext.useModerationOpts()
  let enabled =
    options->Nullable.toOption->Option.flatMap(o => o.enabled) !== Some(false) &&
      Bindings.JsValue.isTruthy(moderationOpts)
  let client = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY"(did),
    queryFn: async ({pageParam}) =>
      await client->RescriptAtproto.Client.call(
        getLists,
        {actor: did, limit: 30, cursor: pageParam},
      ),
    initialPageParam: None,
    getNextPageParam: pageCursor,
    enabled,
    select: data =>
      dataFromFields(
        dict{
          ...dataFields(data),
          "pages": Bindings.JsValue.toUnknown(
            data
            ->Bindings.ReactQuery.infinitePages
            ->Array.map(page =>
              pageFromFields(
                dict{
                  ...pageFields(page),
                  "lists": Bindings.JsValue.toUnknown(
                    pageLists(page)->Array.filter(list => {
                      let decision = Bindings.ProfileModeration.moderateUserListOptional(
                        list,
                        moderationOpts,
                      )
                      !(
                        decision
                        ->Bindings.ProfileModeration.ui("contentList")
                        ->Bindings.ProfileModeration.filters
                        ->Array.some(
                          cause => Bindings.ProfileModeration.causeType(cause) != "muted",
                        )
                      )
                    }),
                  ),
                },
              )
            ),
          ),
        },
      ),
  })
}
