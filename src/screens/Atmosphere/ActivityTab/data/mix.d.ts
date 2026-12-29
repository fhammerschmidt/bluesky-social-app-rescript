import {type ModerationUI} from '@bsky/sdk/moderation'

import {type AtmosphereContent} from '#/components/atmosphere/atmosphereContent'
import {type AtmosphereFeedInterstitial} from '#/components/atmosphere/metrics/types'
import {type ActivityRow} from './rows'
export type RecommendedItem = {
  /** Kept on each row so stale visibility callbacks cannot use a new request. */
  reqId: string
  /** Opaque recommendation source, echoed back with feedback. */
  feedContext?: string
  content: AtmosphereContent
  moderation: ModerationUI
}

export type ActivityFeedInterstitial = {
  key: string
  type: AtmosphereFeedInterstitial
}

export type ActivityFeedRow =
  | {kind: 'activity'; key: string; row: ActivityRow}
  | {
      kind: 'recommended'
      key: string
      item: RecommendedItem
      /** 0-based, among the recommendations in the feed, for feed feedback. */
      recommendationPosition: number
      /**
       * Mixed into activity, so it's labeled on its own. Rows after the
       * section header aren't.
       */
      eyebrow: boolean
    }
  | {
      /** Starts the recommendations that follow the end of activity. */
      kind: 'recommendedHeader'
      key: string
      /** Whether there was activity above it, so the viewer is caught up. */
      caughtUp: boolean
    }
  | {kind: 'interstitial'; key: string; interstitial: ActivityFeedInterstitial}

export function mixActivityFeed(input: {
  activityPages: ActivityRow[][]
  recommendations: RecommendedItem[]
  interstitials?: ActivityFeedInterstitial[]
  isLastPage: boolean
  random: () => number
}): {pages: ActivityFeedRow[][]; recommendedItems: RecommendedItem[]}
export function seededRandom(seed: string): () => number
