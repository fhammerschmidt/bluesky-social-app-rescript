type props = {category?: Null.t<string>, limit?: float}
let getSuggestedUsersForExploreQueryKeyRoot = "unspecced-suggested-users-for-explore"

let createGetSuggestedUsersForExploreQueryKey = (props: props) => (
  getSuggestedUsersForExploreQueryKeyRoot,
  props.category,
  props.limit,
)

let useGetSuggestedUsersForExploreQuery = (props: option<props>) => {
  let props = props->Option.getOr({})
  let client = ListQueryContext.useAppviewClient()
  let {data: preferences} = RecommendationQueries.usePreferences()
  ReactQuery.useStaleQuery({
    staleTime: RecommendationQueries.threeMinutes,
    queryKey: createGetSuggestedUsersForExploreQueryKey(props),
    queryFn: async () => {
      let headers = RecommendationQueries.headers(() =>
        RecommendationQueries.aggregateUserInterests(preferences)
      )
      let data = await RescriptAtproto.Client.callWithHeaders(
        client,
        RecommendationQueries.explore,
        {
          category: RecommendationQueries.optionalCategory(props.category),
          limit: RecommendationQueries.limitOr(props.limit, 10.0),
        },
        {headers: headers},
      )
      RecommendationQueries.aliasRecId(
        data,
        "getSuggestedUsersForExplore response missing recIdStr",
      )
    },
  })
}

let findAllProfilesInQueryData = (queryClient, did) =>
  RecommendationQueries.findAllProfiles(queryClient, getSuggestedUsersForExploreQueryKeyRoot, did)
