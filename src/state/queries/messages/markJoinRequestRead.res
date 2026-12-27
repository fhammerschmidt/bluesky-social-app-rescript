module Types = GroupChatQueryTypes
module Cache = GroupMemberCache
module Client = RescriptAtproto.Client

type response = {}

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external markRead: Client.method<Types.convoParams, response> = "updateJoinRequestsRead"

let useMarkJoinRequestsRead = (convoId: option<string>) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  ReactQuery.useSyncSnapshotErrorMutation({
    runOptimisticError: async () =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        (await Client.call(client, markRead, {convoId: id}))->ignore
      | _ => JsError.throwWithMessage("No convoId provided")
      },
    prepareOptimisticError: () =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        let prevConvo = ReactQuery.getQueryData(queryClient, ConvoCache.convoKey(id))
        ReactQuery.updateQueryData(queryClient, ConvoCache.convoKey(id), old =>
          switch old {
          | Nullable.Value(convo) => Cache.markRead(convo)->Nullable.make
          | _ => old
          }
        )->ignore
        let prevListEntries = ReactQuery.getQueriesData(
          queryClient,
          {queryKey: [ConvoCache.convoListKey]},
        )
        Cache.updateList(queryClient, id, Cache.markRead)
        Some(({prevConvo, prevListEntries}: ConvoCache.snapshot))
      | _ => None
      },
    failOptimisticError: (error, _, context) => {
      Types.logError("Failed to mark join requests as read", {safeMessage: error})
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        context->Option.forEach(snapshot =>
          ConvoCache.rollbackConvoOptimistic(queryClient, id, snapshot)
        )
        ReactQuery.invalidateQueries(queryClient, {queryKey: ConvoCache.convoKey(id)})->ignore
        ReactQuery.invalidateQueries(queryClient, {queryKey: [ConvoCache.convoListKey]})->ignore
      | _ => ()
      }
    },
  })
}
