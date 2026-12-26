module Types = GroupedNotificationTypes
module Unread = NotificationQueryTypes

type load = {
  feed: Types.feed,
  requestedAt: float,
  newestAt: Nullable.t<float>,
  seenAt: Nullable.t<string>,
}

@get external feed: load => Types.feed = "feed"
@get external loadRequestedAt: load => float = "requestedAt"
@get external loadNewestAt: load => Nullable.t<float> = "newestAt"
@get external loadSeenAt: load => Nullable.t<string> = "seenAt"

@val external infinity: float = "Infinity"

let newestOrNegativeInfinity = value =>
  switch value {
  | Nullable.Value(value) => value
  | _ => -infinity
  }

let getShownUpTo = load =>
  Math.max(loadRequestedAt(load), newestOrNegativeInfinity(loadNewestAt(load)) + 1.0)

let parseTime = datetime =>
  if JsValue.isTruthy(datetime) {
    let time = JsDate.parse(Nullable.getUnsafe(datetime))
    Float.isNaN(time) ? None : Some(time)
  } else {
    None
  }

type seenInput = {
  load: load,
  isRefresh: bool,
  snapshot: Nullable.t<Date.t>,
}

@get external seenLoad: seenInput => load = "load"
@get external isRefresh: seenInput => bool = "isRefresh"
@get external snapshot: seenInput => Nullable.t<Date.t> = "snapshot"

// A refresh takes the server snapshot; other first loads retain the existing
// snapshot when present. Without seenAt, everything shown counts as seen.
let nextSeenAt = (input: seenInput) => {
  let load = seenLoad(input)
  let isRefresh = isRefresh(input)
  let snapshot = snapshot(input)
  if JsValue.isTruthy(snapshot) && !isRefresh {
    Nullable.getUnsafe(snapshot)
  } else {
    Date.fromTime(
      switch parseTime(loadSeenAt(load)) {
      | Some(time) => time
      | None => getShownUpTo(load)
      },
    )
  }
}

// The server omits its last five seconds; allow for clock skew and delayed rows.
let \"MARK_READ_SAFETY_WINDOW_MS" = 10000.0

let getMarkReadAt = (load: load) =>
  if feed(load) !== #all {
    None
  } else {
    Some(
      Date.fromTime(
        Math.max(
          newestOrNegativeInfinity(loadNewestAt(load)) + 1.0,
          loadRequestedAt(load) - \"MARK_READ_SAFETY_WINDOW_MS",
        ),
      ),
    )
  }

type peek = GroupedNotificationQueries.peek
@get external requestedAt: peek => float = "requestedAt"
@get external newestAt: peek => option<float> = "newestAt"

let hasNewerThan = (found, top) =>
  if !JsValue.isTruthy(found) {
    false
  } else {
    let found = Nullable.getUnsafe(found)
    if requestedAt(found) <= requestedAt(top) || Option.isNone(newestAt(found)) {
      false
    } else {
      Option.isNone(newestAt(top)) ||
      Option.getUnsafe(newestAt(found)) > Option.getUnsafe(newestAt(top))
    }
  }

type refreshInput = {
  feed: Types.feed,
  isActive: bool,
  check: Nullable.t<Unread.unreadCheck>,
  peek: Nullable.t<peek>,
  top: Nullable.t<peek>,
  isFetchingTop: bool,
}

@get external refreshFeed: refreshInput => Types.feed = "feed"
@get external refreshActive: refreshInput => bool = "isActive"
@get external refreshCheck: refreshInput => Nullable.t<Unread.unreadCheck> = "check"
@get external refreshPeek: refreshInput => Nullable.t<peek> = "peek"
@get external refreshTop: refreshInput => Nullable.t<peek> = "top"
@get external refreshFetching: refreshInput => bool = "isFetchingTop"

let isRefreshPillVisible = (input: refreshInput) => {
  let feed = refreshFeed(input)
  let isActive = refreshActive(input)
  let check = refreshCheck(input)
  let peek = refreshPeek(input)
  let top = refreshTop(input)
  let isFetchingTop = refreshFetching(input)
  if !isActive || !JsValue.isTruthy(top) || isFetchingTop {
    false
  } else {
    let top = Nullable.getUnsafe(top)
    let found = if JsValue.isTruthy(check) {
      let check = Nullable.getUnsafe(check)
      Nullable.make({
        GroupedNotificationQueries.requestedAt: Unread.requestedAt(check),
        newestAt: Unread.feedNewestAt(Unread.newestUnreadAt(check), feed),
      })
    } else {
      Nullable.undefined
    }
    hasNewerThan(found, top) || hasNewerThan(peek, top)
  }
}
