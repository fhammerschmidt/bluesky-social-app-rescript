let \"RQKEY": unit => array<string>

let useAppPasswordsQuery: unit => Bindings.ReactQuery.fullQueryResult<
  array<RescriptAtproto.AppPasswords.t>,
>

let useAppPasswordCreateMutation: unit => Bindings.ReactQuery.variableMutationResult<
  RescriptAtproto.AppPasswords.create,
  RescriptAtproto.AppPasswords.created,
>

let useAppPasswordDeleteMutation: unit => Bindings.ReactQuery.variableMutationResult<
  RescriptAtproto.AppPasswords.revoke,
  unit,
>
