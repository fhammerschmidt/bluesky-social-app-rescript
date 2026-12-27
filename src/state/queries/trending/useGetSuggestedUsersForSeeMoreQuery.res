type props = {category?: Null.t<string>, limit?: float, enabled?: bool}
type keyProps = {category?: Null.t<string>, limit?: float}
let getSuggestedUsersForSeeMoreQueryKeyRoot = "unspecced-suggested-users-for-explore"

let createGetSuggestedUsersForSeeMoreQueryKey = (props: keyProps) => (
  getSuggestedUsersForSeeMoreQueryKeyRoot,
  props.category,
  props.limit,
)

let useGetSuggestedUsersForSeeMoreQuery = (props: option<props>) => {
  let props = props->Option.getOr({})
  let client = ListQueryContext.useAppviewClient()
  let {data: preferences} = RecommendationQueries.usePreferences()
  ReactQuery.useEnabledStaleQuery({
    enabled: props.enabled->Option.getOr(true),
    staleTime: RecommendationQueries.threeMinutes,
    queryKey: createGetSuggestedUsersForSeeMoreQueryKey({
      category: ?props.category,
      limit: ?props.limit,
    }),
    queryFn: async () => {
      let headers = RecommendationQueries.headers(() =>
        RecommendationQueries.aggregateUserInterests(preferences)
      )
      let data = await RescriptAtproto.Client.callWithHeaders(
        client,
        RecommendationQueries.seeMore,
        {
          category: RecommendationQueries.optionalCategory(props.category),
          limit: RecommendationQueries.limitOr(props.limit, 50.0),
        },
        {headers: headers},
      )
      RecommendationQueries.aliasRecId(
        data,
        "getSuggestedUsersForSeeMore response missing recIdStr",
      )
    },
  })
}

let findAllProfilesInQueryData = (queryClient, did) =>
  RecommendationQueries.findAllProfiles(queryClient, getSuggestedUsersForSeeMoreQueryKeyRoot, did)
