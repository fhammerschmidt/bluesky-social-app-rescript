type input = {query: string, limit?: float}
let \"RQKEY": string => (string, string)

let useActorAutocompleteQuery: (
  string,
  option<bool>,
  option<float>,
) => ReactQuery.observedQueryResult<array<ProfileModeration.view>>

let useActorAutocompleteFn: unit => input => promise<array<ProfileModeration.view>>
