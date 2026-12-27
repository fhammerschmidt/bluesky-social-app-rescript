import {type RefObject} from 'react'

import {type useAnalytics} from '#/analytics'
import {type StateContext} from '#/features/feedFeedback/FeedFeedback'
import {type FeedRow as FollowingV2Row} from '#/features/followingV2/home/FollowingV2PostFeed'
import {type LiveNowConfig} from '#/features/liveNow/liveNowState'
import {type FeedRow} from './LegacyPostFeed'

export type ImpressionContext = {
  feedFeedback: Pick<StateContext, 'feedDescriptor'>
  feed: string
  liveNowConfig: LiveNowConfig
  getPostPosition: (
    kind: 'sliceItem' | 'videoGridRow',
    key: string,
  ) => number | undefined
  ax: Pick<ReturnType<typeof useAnalytics>, 'metric' | 'features'>
  seenActorWithStatusRef: RefObject<Set<string>>
  seenPostUrisRef: RefObject<Set<string>>
  seenPerPostUrisRef: RefObject<Set<string>>
}

export function track(
  context: ImpressionContext,
  row: FeedRow | FollowingV2Row,
): void
