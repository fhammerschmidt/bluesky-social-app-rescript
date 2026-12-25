let \"RQKEY": unit => array<string>

let useAppPasswordsQuery: unit => ReactQuery.fullQueryResult<array<RescriptAtproto.AppPasswords.t>>

let useAppPasswordCreateMutation: unit => ReactQuery.variableMutationResult<
  RescriptAtproto.AppPasswords.create,
  RescriptAtproto.AppPasswords.created,
>

let useAppPasswordDeleteMutation: unit => ReactQuery.variableMutationResult<
  RescriptAtproto.AppPasswords.revoke,
  unit,
>
