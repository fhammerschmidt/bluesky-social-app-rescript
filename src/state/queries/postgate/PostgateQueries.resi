type record = PostgatePolicy.record
type queryInput = {postUri: string}
type writeInput = {postUri: string, postgate: record}
type toggleInput = {postUri: string, action: [#enable | #disable]}
let createPostgateQueryKey: string => array<string>
let usePostgateQuery: queryInput => ReactQuery.fullQueryResult<Null.t<record>>
let useWritePostgateMutation: unit => ReactQuery.variableMutationResult<writeInput, unit>
let useToggleQuotepostEnabledMutation: unit => ReactQuery.variableMutationResult<toggleInput, unit>
