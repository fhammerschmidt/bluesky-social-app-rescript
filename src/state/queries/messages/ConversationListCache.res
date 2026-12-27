module Types = GroupChatQueryTypes

type data = Types.listData
type row = Types.convo
type snapshot<'data> = array<(ReactQuery.queryKey, Nullable.t<'data>)>
type status = [#accepted | #request]
type statusFilter = ConversationListCore.statusFilter
type readFilter = ConversationListCore.readFilter
let rootKey = ConversationListCore.rootKey
let partialKey = ConversationListCore.partialKey
let partialReadKey = ConversationListCore.partialReadKey
let findConvo = ConversationListCore.findConvo
let optimisticDelete = ConversationListCore.optimisticDelete
let convoPredicate = ConversationListCore.convoPredicate
let useOnMarkAsRead = ConversationListCore.useOnMarkAsRead

let unreadCount = ConversationListCore.unreadCount
let rowStatus = ConversationListCore.rowStatus
let clearUnread = ConversationListCore.clearUnread
let accept = Types.acceptedConvo

let mapRows = (old: Nullable.t<data>, f) =>
  switch old {
  | Nullable.Value(data) =>
    Types.copyUpdate(data, () => {
      Types.updatedListPages: data.pages->JsArray.map(page =>
        Types.copyUpdate(page, () => {Types.updatedPageConvos: f(page.convos)})
      ),
    })->Nullable.make
  | _ => old
  }

let mapRowsWithIndex = (old: Nullable.t<data>, f) =>
  switch old {
  | Nullable.Value(data) =>
    Types.copyUpdate(data, () => {
      Types.updatedListPages: data.pages->JsArray.mapWithIndex((page, index) =>
        Types.copyUpdate(page, () => {Types.updatedPageConvos: f(page.convos, index)})
      ),
    })->Nullable.make
  | _ => old
  }

let restore = (queryClient, entries: snapshot<'data>) => {
  for entry of Array.asIterable(entries) {
    let (key, data) = entry
    ReactQuery.setQueryData(queryClient, key, data)->ignore
  }
}

let snapshot = (queryClient, queryKey) =>
  ReactQuery.getQueriesData(queryClient, {queryKey: queryKey})

let listSnapshot = (queryClient): snapshot<data> => snapshot(queryClient, [rootKey])

let requestSnapshot = (queryClient): snapshot<ListConversationRequests.data> =>
  snapshot(queryClient, [ListConversationRequests.\"RQKEY_ROOT"])

let badgeSnapshot = (queryClient): snapshot<GetUnreadCounts.counts> =>
  snapshot(queryClient, GetUnreadCounts.\"RQKEY_PARTIAL")

type acceptedOverride = {@as("unreadAcceptedConvos") accepted: float}
type requestOverride = {@as("unreadRequestConvos") requests: float}

let decrementBadge = (old: Nullable.t<GetUnreadCounts.counts>, status) =>
  switch old {
  | Nullable.Value(data) =>
    switch status {
    | "request" =>
      Types.copyUpdate(data, () => {
        requests: data.unreadRequestConvos >= GetUnreadCounts.\"UNREAD_REQUEST_CAP"
          ? data.unreadRequestConvos
          : Math.max(0.0, data.unreadRequestConvos - 1.0),
      })->Nullable.make
    | _ =>
      Types.copyUpdate(data, () => {
        accepted: data.unreadAcceptedConvos >= GetUnreadCounts.\"UNREAD_ACCEPTED_CAP"
          ? data.unreadAcceptedConvos
          : Math.max(0.0, data.unreadAcceptedConvos - 1.0),
      })->Nullable.make
    }
  | _ => old
  }

let clearBadge = (old: Nullable.t<GetUnreadCounts.counts>, status: status) =>
  switch old {
  | Nullable.Value(data) =>
    switch status {
    | #accepted => Types.copyUpdate(data, () => {accepted: 0.0})->Nullable.make
    | #request => Types.copyUpdate(data, () => {requests: 0.0})->Nullable.make
    }
  | _ => old
  }
