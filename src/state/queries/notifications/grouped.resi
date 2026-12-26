let findAllPostsInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<GroupedNotificationTypes.post, unit, unit>

let findAllProfilesInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<GroupedNotificationTypes.profile, unit, unit>

let createGroupedNotificationsQueryKey: GroupedNotificationQueries.feedArgs => (
  string,
  GroupedNotificationQueries.feedArgs,
  GroupedNotificationQueries.keyOptions,
)

let createGroupActorsQueryKey: GroupedNotificationQueries.groupArgs => (
  string,
  GroupedNotificationQueries.groupArgs,
  GroupedNotificationQueries.keyOptions,
)

let refreshGroupedNotifications: (ReactQuery.client, GroupedNotificationTypes.feed) => promise<unit>

let getGroupedNotificationsTop: (
  ReactQuery.client,
  GroupedNotificationTypes.feed,
) => Nullable.t<GroupedNotificationSelect.loadedPage>

let peekGroupedNotifications: (
  RescriptAtproto.Client.t,
  GroupedNotificationTypes.feed,
) => promise<GroupedNotificationQueries.peek>

let useGroupedNotificationsQuery: GroupedNotificationHooks.input => ReactQuery.pagedInfiniteQueryResult<
  GroupedNotificationSelect.data,
>

let useGroupActorsQuery: GroupedNotificationHooks.groupInput => GroupedNotificationHooks.actorsResult
