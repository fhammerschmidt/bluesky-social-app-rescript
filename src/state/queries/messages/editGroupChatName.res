module Types = GroupChatQueryTypes
module Client = RescriptAtproto.Client

type variables = {name: string}
type params = {convoId: string, name: string}
type response = {convo: Types.convo}
type group = {name: string}
type updatedGroup = {@as("kind") nextKind: group}

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external groupSchema: LexiconBindings.schema<group> = "groupConvo"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external editGroup: Client.method<params, response> = "editGroup"

let useEditGroupChatName = (
  convoId: option<string>,
  options: Types.mutationCallbacks<response>,
) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useSyncOptimisticMutation({
    runOptimistic: async ({name}: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        await Client.call(client, editGroup, {convoId: id, name})
      | _ => JsError.throwWithMessage("No convoId provided")
      },
    prepareOptimistic: ({name}: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        Some(
          ConvoCache.updateConvoOptimistic(queryClient, id, prev =>
            switch LexiconBindings.asType(groupSchema, prev.kind) {
            | Nullable.Value(group) =>
              Some(
                Types.copyUpdate(prev, () => {
                  nextKind: Types.copyUpdate(group, (): group => {name: name}),
                }),
              )
            | _ => None
            }
          ),
        )
      | _ => None
      },
    commitOptimistic: data => onSuccess->Option.forEach(callback => callback(data)->ignore),
    failOptimistic: (error, _, context) => {
      Types.logRawError(error)
      switch (convoId, context) {
      | (Some(id), Some(snapshot)) if JsValue.isTruthy(id) =>
        ConvoCache.rollbackConvoOptimistic(queryClient, id, snapshot)
      | _ => ()
      }
      onError->Option.forEach(callback => callback(error)->ignore)
    },
  })
}
