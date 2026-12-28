import {type ReactNode} from 'react'

import {type GroupedNotificationsFeed} from '#/state/queries/notifications/grouped/types'
export function LoadingSkeleton(props: {
  feed: GroupedNotificationsFeed
}): ReactNode
