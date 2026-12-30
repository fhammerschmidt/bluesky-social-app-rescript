type options = {
  category?: Null.t<string>,
  search?: bool,
  overrideInterests: array<string>,
}

type suggested = {actors: array<ProfileModeration.view>, recId: option<string>}

type result = {
  data: Nullable.t<suggested>,
  isLoading: bool,
  error: Nullable.t<unknown>,
  isRefetching: bool,
  refetch: unit => promise<unknown>,
}

// Curated data adds optional recId to the same SDK actor response. Preserve
// its exact object identity and any additional response fields.
external curatedData: Nullable.t<RecommendationQueries.actorData> => Nullable.t<suggested> =
  "%identity"

// Non-English speakers can search by the translated interest instead of
// using the curated recommendations. Both hooks remain mounted every time.
let useSuggestedOnboardingUsers = ({?category, ?search, overrideInterests}: options) => {
  let category = category->Option.getOr(Null.null)
  let search = search->Option.getOr(false)
  let interestsDisplayNames = Interests.useInterestsDisplayNames()
  let curated = UseGetSuggestedOnboardingUsersQuery.useGetSuggestedOnboardingUsersQuery({
    enabled: !search,
    category,
    overrideInterests,
  })
  let query = switch category->Null.toOption {
  | Some(category) if JsValue.isTruthy(category) => interestsDisplayNames->Dict.getUnsafe(category)
  | _ => ""
  }
  let searched = ActorSearchQueries.useActorSearch({enabled: search, query, limit: 10.})
  React.useMemo3((): result => {
    if search {
      let data = switch searched.data {
      | Nullable.Value(data) =>
        Nullable.fromOption(
          Some({actors: data.pages->Array.flatMap(page => page.actors), recId: None}),
        )
      | _ => Nullable.undefined
      }
      {
        data,
        isLoading: searched.isLoading,
        error: searched.error,
        isRefetching: searched.isRefetching,
        refetch: searched.refetch,
      }
    } else {
      {
        data: curatedData(curated.data),
        isLoading: curated.isLoading,
        error: curated.error,
        isRefetching: ReactQuery.isRefetchingObserved(curated),
        refetch: curated.refetch,
      }
    }
  }, (curated, searched, search))
}
