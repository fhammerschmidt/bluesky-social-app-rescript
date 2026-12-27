module Types = GroupChatQueryTypes

type data = Types.listData
type row = Types.convo
type snapshot<'data> = array<(ReactQuery.queryKey, Nullable.t<'data>)>
type status = [#accepted | #request]
type statusFilter = [#accepted | #request | #all]
type readFilter = [#all | #unread]
@module("./list-conversations") external rootKey: string = "RQKEY_ROOT"
@module("./list-conversations") external partialKey: statusFilter => array<string> = "RQKEY_PARTIAL"

@module("./list-conversations")
external partialReadKey: (statusFilter, readFilter) => array<string> = "RQKEY_PARTIAL"

@module("./list-conversations")
external findConvo: (string, data) => Nullable.t<row> = "getConvoFromQueryData"

@module("./list-conversations")
external optimisticDelete: (string, Nullable.t<data>) => Nullable.t<data> = "optimisticDelete"

@module("./list-conversations")
external convoPredicate: row => ReactQuery.query => bool = "convoListQueryPredicate"

@module("./list-conversations") external useOnMarkAsRead: unit => string => unit = "useOnMarkAsRead"

@get external unreadCount: row => float = "unreadCount"
@get external rowStatus: row => string = "status"
type unreadOverride = {@as("unreadCount") nextUnreadCount: float}
let clearUnread = row => Types.copyUpdate(row, () => {nextUnreadCount: 0.0})
let accept = Types.acceptedConvo

let mapRows = (old: Nullable.t<data>, f) =>
  switch old {
  | Nullable.Value(data) =>
    Types.copyUpdate(data, () => {
      Types.pages: data.pages->JsArray.map(page =>
        Types.copyUpdate(page, () => {Types.convos: f(page.convos)})
      ),
    })->Nullable.make
  | _ => old
  }

let mapRowsWithIndex = (old: Nullable.t<data>, f) =>
  switch old {
  | Nullable.Value(data) =>
    Types.copyUpdate(data, () => {
      Types.pages: data.pages->JsArray.mapWithIndex((page, index) =>
        Types.copyUpdate(page, () => {Types.convos: f(page.convos, index)})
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
