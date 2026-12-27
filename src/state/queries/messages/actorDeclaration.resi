type allowIncoming = [#all | #none | #following]
type update = {allowIncoming?: string, allowGroupInvites?: string}
type options = {onSuccess?: unit => unit, onError?: JsPromise.reason => unit}

type declaration = {
  @as("$type") kind: [#"chat.bsky.actor.declaration"],
  allowIncoming: string,
  allowGroupInvites?: string,
}

type putResponse
type mutation = ReactQuery.variableMutationResult<update, putResponse>
type deleteMutation = ReactQuery.bareActionMutationResult<JsPromise.reason>
type fetchInput = {client: RescriptAtproto.Client.t, did?: string}

let useUpdateActorDeclaration: options => mutation
let useDeleteActorDeclaration: unit => deleteMutation
let fetchActorDeclarationRecord: fetchInput => promise<option<declaration>>

let declarationSchema: RescriptAtproto.Client.recordSchema<declaration>
