module Types = GroupedNotificationTypes
type groupInput = {notificationId: string, group: Types.actorGroup}

type actorPages = ReactQuery.infiniteData<GroupActors.groupActorsPage>

type actorsResult = {
  actors: array<Types.profile>,
  hasMore: bool,
  isFetching: bool,
  fetchNextPage: unit => promise<ReactQuery.pagedFetchResult<actorPages>>,
}

let useGroupActorsQuery: groupInput => actorsResult

type input = {feed: Types.feed, enabled?: bool, seenAt?: Date.t}

let useGroupedNotificationsQuery: input => ReactQuery.pagedInfiniteQueryResult<
  GroupedNotificationSelect.data,
>
