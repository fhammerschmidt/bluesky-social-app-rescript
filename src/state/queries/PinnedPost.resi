type input = {postUri: string, postCid: string, action: [#pin | #unpin]}
let usePinnedPostMutation: unit => ReactQuery.variableMutationResult<input, unit>
