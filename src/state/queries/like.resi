type input = {uri: string, cid: string}
type unlikeInput = {uri: string}
type result = {uri: string}
let useLikeMutation: unit => ReactQuery.variableMutationResult<input, result>
let useUnlikeMutation: unit => ReactQuery.variableMutationResult<unlikeInput, unit>
