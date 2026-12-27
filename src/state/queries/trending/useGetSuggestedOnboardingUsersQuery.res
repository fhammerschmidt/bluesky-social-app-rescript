type props = {
  category?: Null.t<string>,
  limit?: float,
  enabled?: bool,
  overrideInterests: array<string>,
}

let getSuggestedOnboardingUsersQueryKeyRoot = "unspecced-suggested-onboarding-users"

let createGetSuggestedOnboardingUsersQueryKey = (props: props) => (
  getSuggestedOnboardingUsersQueryKeyRoot,
  props.category,
  props.limit,
  props.overrideInterests->Array.join(","),
)

let useGetSuggestedOnboardingUsersQuery = (props: props) => {
  let client = ListQueryContext.useAppviewClient()
  let {data: preferences} = RecommendationQueries.usePreferences()
  ReactQuery.useEnabledStaleQuery({
    enabled: JsValue.isTruthy(preferences) && props.enabled !== Some(false),
    staleTime: RecommendationQueries.threeMinutes,
    queryKey: createGetSuggestedOnboardingUsersQueryKey(props),
    queryFn: async () => {
      let headers = RecommendationQueries.headers(() => props.overrideInterests->Array.join(","))
      let data = await RescriptAtproto.Client.callWithHeaders(
        client,
        RecommendationQueries.onboarding,
        {
          category: RecommendationQueries.optionalCategory(props.category),
          limit: RecommendationQueries.limitOr(props.limit, 10.0),
        },
        {headers: headers},
      )
      RecommendationQueries.aliasRecId(
        data,
        "getSuggestedOnboardingUsers response missing recIdStr",
      )
    },
  })
}

let findAllProfilesInQueryData = (queryClient, did) =>
  RecommendationQueries.findAllProfiles(queryClient, getSuggestedOnboardingUsersQueryKeyRoot, did)
