module Types = GroupChatQueryTypes
module Cache = ConversationListCache
module Client = RescriptAtproto.Client
module Requests = ListConversationRequests

type response = {rev?: string}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external acceptConvo: Client.method<Types.convoParams, response> = "acceptConvo"

type options = {
  onMutate?: unit => unit,
  onSuccess?: response => unit,
  onError?: JsPromise.reason => unit,
}

type snapshot = {
  prevConvoListQueries: Cache.snapshot<Cache.data>,
  prevRequestsQueries: Cache.snapshot<Requests.data>,
}

let useAcceptConversation = (convoId, options: options) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let onMutate = options.onMutate
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useSyncOptimisticMutation({
    runOptimistic: async () => await Client.call(client, acceptConvo, {convoId: convoId}),
    prepareOptimistic: () => {
      let prevConvoListQueries = Cache.listSnapshot(queryClient)
      let convoBeingAccepted = ref(Nullable.null)
      let requestLists: Cache.snapshot<Cache.data> = Cache.snapshot(
        queryClient,
        Cache.partialKey(#request),
      )
      for entry of Array.asIterable(requestLists) {
        let (_, data) = entry
        switch data {
        | Nullable.Value(data) =>
          convoBeingAccepted := Cache.findConvo(convoId, data)
          if JsValue.isTruthy(convoBeingAccepted.contents) {
            break
          }
        | _ => ()
        }
      }
      ReactQuery.setQueriesData(queryClient, {queryKey: Cache.partialKey(#request)}, old =>
        Cache.optimisticDelete(convoId, old)
      )->ignore
      switch convoBeingAccepted.contents {
      | Nullable.Value(convo) =>
        let acceptedConvo = Cache.accept(convo)
        ReactQuery.updateMatchingKey(
          queryClient,
          {
            matchingKey: Cache.partialKey(#accepted),
            keyPredicate: Cache.convoPredicate(acceptedConvo),
          },
          old =>
            Cache.mapRowsWithIndex(old, (rows, index) => {
              let remaining = rows->Array.filter(convo => convo.id != convoId)
              if index == 0 {
                let firstPage = [acceptedConvo]
                JsArray.pushSpread(firstPage, remaining)->ignore
                firstPage
              } else {
                remaining
              }
            }),
        )->ignore
      | _ => ()
      }
      let prevRequestsQueries = Cache.requestSnapshot(queryClient)
      ReactQuery.setQueriesData(queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]}, old =>
        Requests.optimisticDelete(convoId, old)
      )->ignore
      onMutate->Option.forEach(callback => callback()->ignore)
      Some({prevConvoListQueries, prevRequestsQueries})
    },
    commitOptimistic: data => {
      ReactQuery.invalidateQueries(queryClient, {queryKey: [Cache.rootKey]})->ignore
      ReactQuery.invalidateQueries(queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]})->ignore
      onSuccess->Option.forEach(callback => callback(data)->ignore)
    },
    failOptimistic: (error, _, context) => {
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
