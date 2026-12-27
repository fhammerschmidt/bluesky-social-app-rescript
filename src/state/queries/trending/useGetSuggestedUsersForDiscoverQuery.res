type props = {limit?: float}
let getSuggestedUsersForDiscoverQueryKeyRoot = "unspecced-suggested-users-for-explore"

let createGetSuggestedUsersForDiscoverQueryKey = (props: props) => (
  getSuggestedUsersForDiscoverQueryKeyRoot,
  props.limit,
)

let useGetSuggestedUsersForDiscoverQuery = (props: option<props>) => {
  let props = props->Option.getOr({})
  let client = ListQueryContext.useAppviewClient()
  let {data: preferences} = RecommendationQueries.usePreferences()
  ReactQuery.useStaleQuery({
    staleTime: RecommendationQueries.threeMinutes,
    queryKey: createGetSuggestedUsersForDiscoverQueryKey(props),
    queryFn: async () => {
      let headers = RecommendationQueries.headers(() =>
        RecommendationQueries.aggregateUserInterests(preferences)
      )
      let data = await RescriptAtproto.Client.callWithHeaders(
        client,
        RecommendationQueries.discover,
        {limit: RecommendationQueries.limitOr(props.limit, 10.0)},
        {headers: headers},
      )
      RecommendationQueries.aliasRecId(
        data,
        "getSuggestedUsersForDiscover response missing recIdStr",
      )
    },
  })
}

let findAllProfilesInQueryData = (queryClient, did) =>
  RecommendationQueries.findAllProfiles(queryClient, getSuggestedUsersForDiscoverQueryKeyRoot, did)
