import {
  type InfiniteData,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import {type LoadedGroupedNotificationsPage} from '../grouped'
import {type GroupActorsPage} from './groupActors'
import {type ActorGroup, type GroupedNotificationsFeed} from './types'

export function useGroupActorsQuery(input: {
  notificationId: string
  group: ActorGroup
}): {
  actors: app.bsky.actor.defs.ProfileViewBasic[]
  hasMore: boolean
  isFetching: boolean
  fetchNextPage: UseInfiniteQueryResult<
    InfiniteData<GroupActorsPage>
  >['fetchNextPage']
}

export function useGroupedNotificationsQuery(input: {
  feed: GroupedNotificationsFeed
  enabled?: boolean
  seenAt?: Date
}): UseInfiniteQueryResult<
  InfiniteData<LoadedGroupedNotificationsPage, string | undefined>
>
