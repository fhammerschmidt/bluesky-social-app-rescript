module Types = GroupChatQueryTypes
module Cache = ConversationListCache
module Client = RescriptAtproto.Client
module Requests = ListConversationRequests

type params = {status: Cache.status}
type response = {updatedCount: int}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external updateAllRead: Client.method<params, response> = "updateAllRead"

type options = {
  onMutate?: unit => unit,
  onSuccess?: unit => unit,
  onError?: JsPromise.reason => unit,
}

type snapshot = {
  prevConvoListQueries: Cache.snapshot<Cache.data>,
  prevRequestsQueries: Cache.snapshot<Requests.data>,
  prevUnreadCountsQueries: Cache.snapshot<GetUnreadCounts.counts>,
}

let useUpdateAllRead = (status: Cache.status, options: options) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let onMutate = options.onMutate
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useSyncOptimisticMutation({
    runOptimistic: async () => await Client.call(client, updateAllRead, {status: status}),
    prepareOptimistic: () => {
      let prevConvoListQueries = Cache.listSnapshot(queryClient)
      ReactQuery.setQueriesData(
        queryClient,
        {queryKey: Cache.partialKey(status :> Cache.statusFilter)},
        old => Cache.mapRows(old, rows => rows->JsArray.map(Cache.clearUnread)),
      )->ignore
      ReactQuery.setQueriesData(queryClient, {queryKey: Cache.partialReadKey(#all, #unread)}, old =>
        Cache.mapRows(old, rows =>
          rows->Array.filter(convo => Cache.rowStatus(convo) !== (status :> string))
        )
      )->ignore
      let prevRequestsQueries = if status == #request {
        let prev = Cache.requestSnapshot(queryClient)
        ReactQuery.setQueriesData(
          queryClient,
          {queryKey: [Requests.\"RQKEY_ROOT"]},
          Requests.markAllRead,
        )->ignore
        prev
      } else {
        []
      }
      let prevUnreadCountsQueries = Cache.badgeSnapshot(queryClient)
      ReactQuery.setQueriesData(queryClient, {queryKey: GetUnreadCounts.\"RQKEY_PARTIAL"}, old =>
        Cache.clearBadge(old, status)
      )->ignore
      onMutate->Option.forEach(callback => callback()->ignore)
      Some({prevConvoListQueries, prevRequestsQueries, prevUnreadCountsQueries})
    },
    commitOptimistic: _ => {
      ReactQuery.invalidateQueries(
        queryClient,
        {queryKey: GetUnreadCounts.\"RQKEY_PARTIAL"},
      )->ignore
      ReactQuery.invalidateQueries(
        queryClient,
        {queryKey: Cache.partialKey(status :> Cache.statusFilter)},
      )->ignore
      ReactQuery.invalidateQueries(
        queryClient,
        {queryKey: Cache.partialReadKey(#all, #unread)},
      )->ignore
      if status == #request {
        ReactQuery.invalidateQueries(queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]})->ignore
      }
      onSuccess->Option.forEach(callback => callback()->ignore)
    },
    failOptimistic: (error, _, context) => {
      Types.logRawError(error)
      context->Option.forEach(snapshot => {
        Cache.restore(queryClient, snapshot.prevConvoListQueries)
        Cache.restore(queryClient, snapshot.prevRequestsQueries)
        Cache.restore(queryClient, snapshot.prevUnreadCountsQueries)
      })
      ReactQuery.invalidateQueries(queryClient, {queryKey: [Cache.rootKey]})->ignore
      if status == #request {
        ReactQuery.invalidateQueries(queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]})->ignore
      }
      onError->Option.forEach(callback => callback(error)->ignore)
    },
  })
}
