module Types = GroupedNotificationTypes
module Select = GroupedNotificationSelect
module Notification = RescriptAtproto.Notification

let groupedNotificationsQueryKeyRoot = "grouped-notifications"
let groupActorsQueryKeyRoot = "group-actors"
type feedArgs = {feed: Types.feed}
type groupArgs = {notificationId: string}
type keyOptions = {}

@module("#/state/queries/util")
external createKey: (string, 'args) => (string, 'args, keyOptions) = "createQueryKey"

let createGroupedNotificationsQueryKey = (args: feedArgs) =>
  createKey(groupedNotificationsQueryKeyRoot, args)

let createGroupActorsQueryKey = (args: groupArgs) => createKey(groupActorsQueryKeyRoot, args)

@get external rawPageParams: Select.data => array<option<string>> = "pageParams"
@get external rawPages: Select.data => array<Select.loadedPage> = "pages"

@obj
external firstPageOnly: (
  ~pageParams: array<option<string>>,
  ~pages: array<Select.loadedPage>,
) => Select.data = ""

// Trim to the first cached page, including inactive feeds, before refetching.
let refreshGroupedNotifications = async (client, feed: Types.feed) => {
  let queryKey = createGroupedNotificationsQueryKey({feed: feed})
  ReactQuery.updateQueryData(client, queryKey, data =>
    if JsValue.isTruthy(data) {
      let data = Nullable.getUnsafe(data)
      Nullable.make(
        firstPageOnly(
          ~pageParams=JsArray.slice(rawPageParams(data), 0.0, 1.0),
          ~pages=JsArray.slice(rawPages(data), 0.0, 1.0),
        ),
      )
    } else {
      data
    }
  )->ignore
  await ReactQuery.invalidateWithRefetchType(client, {queryKey, refetchType: #all})
  ()
}

// Read the first loaded page directly from the cache.
let getGroupedNotificationsTop = (client, feed: Types.feed) =>
  switch ReactQuery.getQueryData(client, createGroupedNotificationsQueryKey({feed: feed})) {
  | Nullable.Value(data) => JsArray.getNullable(rawPages(data), 0)
  | _ => Nullable.undefined
  }

type params = {feed: Types.feed, limit: float, cursor?: Nullable.t<string>}

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external groupedMethod: RescriptAtproto.Client.method<params, Notification.response> =
  "getGroupedNotifications"

@obj external peekParams: (~feed: Types.feed, ~limit: float) => params = ""

@obj
external pageParams: (~feed: Types.feed, ~limit: float, ~cursor: Nullable.t<string>) => params = ""

type peek = {requestedAt: float, newestAt: option<float>}

// Request only the newest group; unrelated to the unread count.
let peekGroupedNotifications = async (client, feed) => {
  let requestedAt = Date.now()
  let res = await RescriptAtproto.Client.call(client, groupedMethod, peekParams(~feed, ~limit=1.0))
  {requestedAt, newestAt: GroupedNotificationDates.getNewestAt(Notification.groups(res))}
}

let pageSize = 30.0
type input = ReactQuery.pageParam<Nullable.t<string>>
@get external pageParam: input => Nullable.t<string> = "pageParam"
@obj external hydrationOptions: (~viewerDid: Nullable.t<string>) => Hydrate.options = ""
@module("#/env") external isNative: bool = "IS_NATIVE"

@val @scope("Object")
external appendRequestedAt: (
  @as(json`{}`) _,
  Types.hydratedPage,
  {"requestedAt": float},
) => Select.loadedPage = "assign"

external copiedLoadedPage: dict<unknown> => Select.loadedPage = "%identity"

let appendRequestTime = (page, requestedAt) => {
  if isNative {
    appendRequestedAt(page, {"requestedAt": requestedAt})
  } else {
    let target = dict{}
    JsObject.copyOwnEnumerableTo(target, page)
    JsObject.defineProperty(
      target,
      JsObject.String("requestedAt"),
      {value: JsValue.toUnknown(requestedAt), enumerable: true, configurable: true, writable: true},
    )->ignore
    copiedLoadedPage(target)
  }
}

// Keep the native async boundary and read the page parameter before the clock.
let loadGroupedNotificationsPage = async (client, feed: Types.feed, viewerDid, input) => {
  let cursor = pageParam(input)
  let requestedAt = Date.now()
  let res = await RescriptAtproto.Client.call(
    client,
    groupedMethod,
    pageParams(~feed, ~limit=pageSize, ~cursor),
  )
  appendRequestTime(Hydrate.hydratePage(res, hydrationOptions(~viewerDid)), requestedAt)
}
