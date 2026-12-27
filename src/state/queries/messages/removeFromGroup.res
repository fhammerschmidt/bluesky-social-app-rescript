module Types = GroupChatQueryTypes
module Cache = GroupMemberCache
module Client = RescriptAtproto.Client

type variables = {members: array<string>}
type params = {convoId: string, members: array<string>}
type response = {convo: Types.convo}

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external removeMembers: Client.method<params, response> = "removeMembers"

let useRemoveFromGroupChat = (
  convoId: option<string>,
  options: Types.mutationCallbacks<response>,
) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useSyncOptimisticMutation({
    runOptimistic: async ({members}: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        await Client.call(client, removeMembers, {convoId: id, members})
      | _ => JsError.throwWithMessage("No convoId provided")
      },
    prepareOptimistic: ({members}: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        let snapshot = Cache.capture(queryClient, id)
        Cache.updateSingle(queryClient, id, Cache.remove(members, _))
        Cache.updateList(queryClient, id, Cache.remove(members, _))
        Cache.updateMembers(queryClient, id, prev =>
          prev->Array.filter(member => !Array.includes(members, ProfileModeration.did(member)))
        )
        Some(snapshot)
      | _ => None
      },
    commitOptimistic: data => onSuccess->Option.forEach(callback => callback(data)->ignore),
    failOptimistic: (reason, _, context) => {
      Types.logRawError(reason)
      switch (convoId, context) {
      | (Some(id), Some(snapshot)) if JsValue.isTruthy(id) =>
        Cache.rollback(queryClient, id, snapshot)
      | _ => ()
      }
      onError->Option.forEach(callback => callback(reason)->ignore)
    },
  })
}
