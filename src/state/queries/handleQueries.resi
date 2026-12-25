type handleInput = {handle: string}
type options = {onSuccess?: string => unit}
type resolved = {did: string}
let fiveMinutes: float
let resolveHandle: RescriptAtproto.Client.method<handleInput, resolved>
let useFetchHandle: unit => string => promise<string>
let useFetchDid: unit => string => promise<string>

let useUpdateHandleMutation: Nullable.t<options> => Bindings.ReactQuery.variableMutationResult<
  handleInput,
  unit,
>
