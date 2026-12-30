let snoozeBirthdateUpdateAllowedForDid: string => unit
let hasSnoozedBirthdateUpdateForDid: string => bool
let useIsBirthdateUpdateAllowed: unit => bool
type variables = {birthDate: Date.t}
let useBirthdateMutation: unit => ReactQuery.variableMutationResult<variables, unit>
