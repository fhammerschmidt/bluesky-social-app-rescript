module Types = GroupedNotificationTypes
module Unread = NotificationQueryTypes

type load = {
  feed: Types.feed,
  requestedAt: float,
  newestAt: Nullable.t<float>,
  seenAt: Nullable.t<string>,
}

type seenInput = {
  load: load,
  isRefresh: bool,
  snapshot: Nullable.t<Date.t>,
}

let nextSeenAt: seenInput => Date.t
let \"MARK_READ_SAFETY_WINDOW_MS": float
let getMarkReadAt: load => option<Date.t>

type peek = GroupedNotificationQueries.peek

type refreshInput = {
  feed: Types.feed,
  isActive: bool,
  check: Nullable.t<Unread.unreadCheck>,
  peek: Nullable.t<peek>,
  top: Nullable.t<peek>,
  isFetchingTop: bool,
}

let isRefreshPillVisible: refreshInput => bool
