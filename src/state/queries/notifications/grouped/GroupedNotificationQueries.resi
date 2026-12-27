module Types = GroupedNotificationTypes
module Select = GroupedNotificationSelect

type feedArgs = {feed: Types.feed}
type groupArgs = {notificationId: string}
type peek = {requestedAt: float, newestAt: option<float>}
type input = ReactQuery.pageParam<Nullable.t<string>>
let groupedNotificationsQueryKeyRoot: string
let groupActorsQueryKeyRoot: string
let createGroupedNotificationsQueryKey: feedArgs => StructuredQueryKey.structured<feedArgs>
let createGroupActorsQueryKey: groupArgs => StructuredQueryKey.structured<groupArgs>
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
