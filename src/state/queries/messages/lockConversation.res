module Types = GroupChatQueryTypes
module Client = RescriptAtproto.Client

type variables = {lock: bool, silent?: bool}
type response = {convo: Types.convo}

type options = {
  onSuccess?: (response, variables) => unit,
  onError?: (JsPromise.reason, variables) => unit,
}

type group = {lockStatus: string}
type updatedGroup = {@as("kind") nextKind: group}

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external groupSchema: LexiconBindings.schema<group> = "groupConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external lockConvo: Client.method<Types.convoParams, response> = "lockConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external unlockConvo: Client.method<Types.convoParams, response> = "unlockConvo"

let useLockConvo = (convoId: option<string>, options: options) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useSyncVariableSnapshotMutation({
    runVariableSnapshot: async (variables: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        await Client.call(client, variables.lock ? lockConvo : unlockConvo, {convoId: id})
      | _ => JsError.throwWithMessage("No convoId provided")
      },
    prepareVariableSnapshot: (variables: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        Some(
          ConvoCache.updateConvoOptimistic(queryClient, id, prev =>
            switch LexiconBindings.asType(groupSchema, prev.kind) {
            | Nullable.Value(group) =>
              Some(
                Types.copyUpdate(prev, () => {
                  nextKind: Types.copyUpdate(
                    group,
                    () => {lockStatus: variables.lock ? "locked" : "unlocked"},
                  ),
                }),
              )
            | _ => None
            }
          ),
        )
      | _ => None
      },
    commitVariableSnapshot: (data, vars) =>
      onSuccess->Option.forEach(callback => callback(data, vars)->ignore),
    failVariableSnapshot: (error, vars, context) => {
      switch (convoId, context) {
      | (Some(id), Some(snapshot)) if JsValue.isTruthy(id) =>
        ConvoCache.rollbackConvoOptimistic(queryClient, id, snapshot)
      | _ => ()
      }
      onError->Option.forEach(callback => callback(error, vars)->ignore)
    },
  })
}
