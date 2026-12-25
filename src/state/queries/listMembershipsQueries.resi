type profile = ProfileModeration.view

type addOptions = {
  subject?: profile,
  onSuccess?: RescriptAtproto.Client.writeRef => unit,
  onError?: JsPromise.reason => unit,
}

type addVariables = {listUri: string, actorDid: string}

let useListMembershipAddMutation: option<addOptions> => ReactQuery.variableMutationResult<
  addVariables,
  RescriptAtproto.Client.writeRef,
>

type removeOptions = {
  onSuccess?: Nullable.t<unit> => unit,
  onError?: JsPromise.reason => unit,
}

type removeVariables = {listUri: string, actorDid: string, membershipUri: string}

let useListMembershipRemoveMutation: option<removeOptions> => ReactQuery.variableMutationResult<
  removeVariables,
  unit,
>
