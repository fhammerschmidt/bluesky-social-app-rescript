type page
@get external pageFeeds: page => array<RescriptAtproto.FeedView.t> = "feeds"
@get external pageCursor: page => option<string> = "cursor"
external pageFields: page => dict<unknown> = "%identity"
external pageFromFields: dict<unknown> => page = "%identity"
external dataFields: Bindings.ReactQuery.infiniteData<page> => dict<unknown> = "%identity"
external dataFromFields: dict<unknown> => Bindings.ReactQuery.infiniteData<page> = "%identity"
let \"RQKEY_ROOT" = "profile-feedgens"
let \"RQKEY" = did => [\"RQKEY_ROOT", did]
type params = {actor: string, limit: int, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getActorFeeds: RescriptAtproto.Client.method<params, page> = "getActorFeeds"

type options = {enabled: option<bool>}

let likes = feed =>
  switch RescriptAtproto.FeedView.likeCount(feed) {
  | Nullable.Value(count) if Bindings.JsValue.isTruthy(count) => count
  | _ => 0.0
  }

let useProfileFeedgensQuery = (did, options: Nullable.t<options>) => {
  let moderationOpts = ListQueryContext.useModerationOpts()
  let enabled =
    options->Nullable.toOption->Option.flatMap(o => o.enabled) !== Some(false) &&
      Bindings.JsValue.isTruthy(moderationOpts)
  let client = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useInfiniteQuery({
    queryKey: \"RQKEY"(did),
    queryFn: async ({pageParam}) => {
      let data = await client->RescriptAtproto.Client.call(
        getActorFeeds,
        {actor: did, limit: 50, cursor: pageParam},
      )
      pageFeeds(data)->Array.sort((a, b) => likes(b) - likes(a))
      data
    },
    initialPageParam: None,
    getNextPageParam: pageCursor,
    enabled,
    select: data =>
      dataFromFields(
        dict{
          ...dataFields(data),
          "pages": Bindings.JsValue.toUnknown(
            data.pages->Array.map(page =>
              pageFromFields(
                dict{
                  ...pageFields(page),
                  "feeds": Bindings.JsValue.toUnknown(
                    pageFeeds(page)->Array.filter(feed => {
                      let decision = Bindings.ProfileModeration.moderateFeedGenerator(
                        feed,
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
