module Types = GroupChatQueryTypes
module Client = RescriptAtproto.Client

type variables = {mute: bool}
type response = {convo: Types.convo}
type mutedOverride = {@as("muted") nextMuted: bool}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external muteConvo: Client.method<Types.convoParams, response> = "muteConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external unmuteConvo: Client.method<Types.convoParams, response> = "unmuteConvo"

let useMuteConvo = (convoId: option<string>, options: Types.mutationCallbacks<response>) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useSyncOptimisticMutation({
    runOptimistic: async ({mute}: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        await Client.call(client, mute ? muteConvo : unmuteConvo, {convoId: id})
      | _ => JsError.throwWithMessage("No convoId provided")
      },
    prepareOptimistic: ({mute}: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        Some(
          ConvoCache.updateConvoOptimistic(queryClient, id, prev => Some(
            Types.copyUpdate(prev, () => {nextMuted: mute}),
          )),
        )
      | _ => None
      },
    commitOptimistic: data => onSuccess->Option.forEach(callback => callback(data)->ignore),
    failOptimistic: (error, _, context) => {
      switch (convoId, context) {
      | (Some(id), Some(snapshot)) if JsValue.isTruthy(id) =>
        ConvoCache.rollbackConvoOptimistic(queryClient, id, snapshot)
      | _ => ()
      }
      onError->Option.forEach(callback => callback(error)->ignore)
    },
  })
}
