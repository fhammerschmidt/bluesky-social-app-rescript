type detailedArgs = {dids: array<string>}
type labelerOptions = {did?: string, enabled?: bool}
type subscription = {did: string, subscribe: bool}
let labelerInfoQueryKey: string => array<string>
let labelersInfoQueryKey: array<string> => (string, array<string>)

let useLabelerInfoQuery: labelerOptions => ReactQuery.fullQueryResult<
  option<ProfileModeration.labeler>,
>

let useLabelersInfoQuery: detailedArgs => ReactQuery.fullQueryResult<
  array<ProfileModeration.labeler>,
>

let useLabelersDetailedInfoQuery: detailedArgs => ReactQuery.fullQueryResult<
  array<ProfileModeration.labeler>,
>

let useRemoveLabelersMutation: unit => ReactQuery.variableMutationResult<detailedArgs, unit>
let useLabelerSubscriptionMutation: unit => ReactQuery.variableMutationResult<subscription, unit>
