type key = StructuredQueryKey.structured<dict<unit>>

type response = PreferenceDefaults.response

let preferencesQueryKey: key
let usePreferencesQuery: unit => ReactQuery.fullQueryResult<response>
