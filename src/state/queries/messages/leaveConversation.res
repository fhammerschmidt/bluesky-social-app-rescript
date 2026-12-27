module Types = GroupChatQueryTypes
module Cache = ConversationListCache
module Client = RescriptAtproto.Client
module Requests = ListConversationRequests

type response = {rev: string, convoId: string}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external leaveConvo: Client.method<Types.convoParams, response> = "leaveConvo"

let rqkeyRoot = "leave-convo"
let \"RQKEY" = convoId => (rqkeyRoot, convoId)

type options = {
  onMutate?: unit => unit,
  onSuccess?: response => unit,
  onError?: JsPromise.reason => unit,
}

type snapshot = {
  prevConvoListQueries: Cache.snapshot<Cache.data>,
  prevRequestsQueries: Cache.snapshot<Requests.data>,
}

let useLeaveConvo = (convoId: option<string>, options: options) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let onMutate = options.onMutate
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useSyncKeyedSnapshotMutation({
    snapshotMutationKey: \"RQKEY"(convoId),
    runKeyedSnapshot: async () =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) => await Client.call(client, leaveConvo, {convoId: id})
      | _ => JsError.throwWithMessage("No convoId provided")
      },
    prepareKeyedSnapshot: () => {
      let prevConvoListQueries = Cache.listSnapshot(queryClient)
      ReactQuery.setQueriesData(queryClient, {queryKey: [Cache.rootKey]}, old =>
        Cache.mapRows(old, rows => rows->Array.filter(convo => Some(convo.id) !== convoId))
      )->ignore
      let prevRequestsQueries = Cache.requestSnapshot(queryClient)
      ReactQuery.setQueriesData(queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]}, old =>
        switch convoId {
        | Some(id) if JsValue.isTruthy(id) => Requests.optimisticDelete(id, old)
        | _ => old
        }
      )->ignore
      onMutate->Option.forEach(callback => callback()->ignore)
      Some({prevConvoListQueries, prevRequestsQueries})
    },
    commitKeyedSnapshot: data => {
      ReactQuery.invalidateQueries(queryClient, {queryKey: [Cache.rootKey]})->ignore
      ReactQuery.invalidateQueries(queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]})->ignore
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        JoinLinks.invalidateJoinLinkPreviewsForConvo(queryClient, id)->ignore
      | _ => ()
      }
      onSuccess->Option.forEach(callback => callback(data)->ignore)
    },
    failKeyedSnapshot: (error, _, context) => {
      Types.logRawError(error)
      context->Option.forEach(snapshot => {
        Cache.restore(queryClient, snapshot.prevConvoListQueries)
        Cache.restore(queryClient, snapshot.prevRequestsQueries)
      })
      ReactQuery.invalidateQueries(queryClient, {queryKey: [Cache.rootKey]})->ignore
      ReactQuery.invalidateQueries(queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]})->ignore
      onError->Option.forEach(callback => callback(error)->ignore)
    },
  })
}
