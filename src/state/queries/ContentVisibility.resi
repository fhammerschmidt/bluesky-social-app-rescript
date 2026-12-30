type record = {
  @as("$type") tag: [#"app.bsky.actor.contentVisibilityDeclaration"],
  hideFromAlgorithmicRecommendations: bool,
}

type queryInput = {did: string}
let contentVisibilityQueryKey: string => StructuredQueryKey.structured<queryInput>
let useContentVisibilityQuery: unit => ReactQuery.fullQueryResult<record>
let useContentVisibilityMutation: unit => ReactQuery.variableMutationResult<bool, record>
