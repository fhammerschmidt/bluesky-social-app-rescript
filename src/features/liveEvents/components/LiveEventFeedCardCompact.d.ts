import {type ReactElement} from 'react'

import {type LiveEventFeed, type LiveEventFeedMetricContext} from '../types'

export function LiveEventFeedCardCompact(props: {
  feed: LiveEventFeed
  metricContext: LiveEventFeedMetricContext
}): ReactElement
