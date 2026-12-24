type profile = Bindings.ProfileModeration.view

type addOptions = {
  subject?: profile,
  onSuccess?: RescriptAtproto.Client.writeRef => unit,
  onError?: Bindings.JsPromise.reason => unit,
}

type addVariables = {listUri: string, actorDid: string}

let useListMembershipAddMutation: option<addOptions> => Bindings.ReactQuery.variableMutationResult<
  addVariables,
  RescriptAtproto.Client.writeRef,
>

type removeOptions = {
  onSuccess?: Nullable.t<unit> => unit,
  onError?: Bindings.JsPromise.reason => unit,
}

type removeVariables = {listUri: string, actorDid: string, membershipUri: string}

let useListMembershipRemoveMutation: option<
  removeOptions,
> => Bindings.ReactQuery.variableMutationResult<removeVariables, unit>
