import {type PlanInput} from '#/view/com/posts/postFeedRows'
import {type FeedRow} from './PostFeed'

export type PlanFollowingV2Input = {
  common: PlanInput
  isAnchored: boolean
  isRetryingError: boolean
  refreshError: Error | undefined | null
}

export function plan(input: PlanFollowingV2Input): FeedRow[]
