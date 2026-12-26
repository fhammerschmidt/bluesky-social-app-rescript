module Types = GroupedNotificationTypes
module Select = GroupedNotificationSelect

type feedArgs = {feed: Types.feed}
type groupArgs = {notificationId: string}
type keyOptions = {}
type peek = {requestedAt: float, newestAt: option<float>}
type input = ReactQuery.pageParam<Nullable.t<string>>
let groupedNotificationsQueryKeyRoot: string
let groupActorsQueryKeyRoot: string
let createGroupedNotificationsQueryKey: feedArgs => (string, feedArgs, keyOptions)
let createGroupActorsQueryKey: groupArgs => (string, groupArgs, keyOptions)
let refreshGroupedNotifications: (ReactQuery.client, Types.feed) => promise<unit>
let getGroupedNotificationsTop: (ReactQuery.client, Types.feed) => Nullable.t<Select.loadedPage>
let peekGroupedNotifications: (RescriptAtproto.Client.t, Types.feed) => promise<peek>
let pageSize: float

let loadGroupedNotificationsPage: (
  RescriptAtproto.Client.t,
  Types.feed,
  Nullable.t<string>,
  input,
) => promise<Select.loadedPage>
