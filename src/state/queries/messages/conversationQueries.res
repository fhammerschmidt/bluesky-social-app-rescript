module Types = GroupChatQueryTypes
module Cache = ConversationListCache
module Client = RescriptAtproto.Client

type response = {convo: Types.convo}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getConvo: Client.method<Types.convoParams, response> = "getConvo"

type readParams = {convoId: string, messageId: option<string>}
type readResponse = {}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external updateRead: Client.method<readParams, readResponse> = "updateRead"

@module("#/state/queries") @scope("STALE") external forever: float = "INFINITY"
let \"RQKEY_ROOT" = "convo"
let \"RQKEY" = id => [\"RQKEY_ROOT", id]

let useConvoQuery = (props: Types.convoParams) => {
  let client = ListQueryContext.useChatClient()
  let convoId = props.convoId
  ReactQuery.useStaleQuery({
    queryKey: \"RQKEY"(convoId),
    queryFn: async () => (await Client.call(client, getConvo, {convoId: convoId})).convo,
    staleTime: forever,
  })
}

let precacheConvoQuery = (queryClient, convo: Types.convo) => {
  ReactQuery.setQueryData(queryClient, \"RQKEY"(convo.id), convo)->ignore
}

type readVariables = {convoId?: string, messageId?: string}

type snapshot = {
  prevListQueries: Cache.snapshot<Cache.data>,
  prevUnreadCountsQueries: Cache.snapshot<GetUnreadCounts.counts>,
}

let useMarkAsReadMutation = () => {
  let optimisticUpdate = Cache.useOnMarkAsRead()
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  ReactQuery.useSyncVariableSnapshotMutation({
    runVariableSnapshot: async (vars: readVariables) =>
      switch vars.convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        (await Client.call(client, updateRead, {convoId: id, messageId: vars.messageId}))->ignore
      | _ => JsError.throwWithMessage("No convoId provided")
      },
    prepareVariableSnapshot: (vars: readVariables) =>
      switch vars.convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        let prevListQueries: Cache.snapshot<Cache.data> = Cache.listSnapshot(queryClient)
        let unreadStatus = ref(None)
        // Scan past stale zero-count copies; another filtered cache can still contain unread state.
        for entry of Array.asIterable(prevListQueries) {
          let (_, data) = entry
          switch data {
          | Nullable.Value(data) =>
            switch Cache.findConvo(id, data) {
            | Nullable.Value(convo) if JsValue.isTruthy(Cache.unreadCount(convo)) =>
              unreadStatus := Some(Cache.rowStatus(convo))
              break
            | _ => ()
            }
          | _ => ()
          }
        }
        optimisticUpdate(id)
        let prevUnreadCountsQueries = Cache.badgeSnapshot(queryClient)
        switch unreadStatus.contents {
        | Some(status) if JsValue.isTruthy(status) =>
          ReactQuery.setQueriesData(
            queryClient,
            {queryKey: GetUnreadCounts.\"RQKEY_PARTIAL"},
            old => Cache.decrementBadge(old, status),
          )->ignore
        | _ => ()
        }
        Some({prevListQueries, prevUnreadCountsQueries})
      | _ => JsError.throwWithMessage("No convoId provided")
      },
    commitVariableSnapshot: (_, vars) =>
      switch vars.convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        ReactQuery.invalidateQueries(
          queryClient,
          {queryKey: GetUnreadCounts.\"RQKEY_PARTIAL"},
        )->ignore
        ReactQuery.setQueriesData(queryClient, {queryKey: [Cache.rootKey]}, (
          old: Nullable.t<Cache.data>,
        ) =>
          switch old {
          | Nullable.Value(data) =>
            switch Cache.findConvo(id, data) {
            | Nullable.Value(_) =>
              Cache.mapRows(old, rows =>
                rows->JsArray.map(convo => convo.id == id ? Cache.clearUnread(convo) : convo)
              )
            | _ => Nullable.undefined
            }
          | _ => old
          }
        )->ignore
      | _ => ()
      },
    failVariableSnapshot: (_, _, context) =>
      context->Option.forEach(snapshot => {
        Cache.restore(queryClient, snapshot.prevListQueries)
        Cache.restore(queryClient, snapshot.prevUnreadCountsQueries)
      }),
  })
}

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.flatMapGenerator(
    () => {
      let entries: Cache.snapshot<Types.convo> = ReactQuery.getQueriesData(
        queryClient,
        {queryKey: [\"RQKEY_ROOT"]},
      )
      entries->Array.asIterable
    },
    ((_, data)) =>
      switch data {
      | Nullable.Value(convo) => ListConvoMembers.matchingMembers(convo.members, did)
      | _ => []->Array.asIterable
      },
  )
