import {type JSX} from 'react'
import {type ModerationDecision} from '@bsky/sdk/moderation'

import {type ReasonFeedSource} from '#/lib/api/feed/types'
import {type app} from '#/lexicons'
export function PostFeedReason(props: {
  reason:
    | ReasonFeedSource
    | app.bsky.feed.defs.ReasonRepost
    | app.bsky.feed.defs.ReasonPin
    | {[k: string]: unknown; $type: string}
  moderation?: ModerationDecision
  onOpenReposter?: () => void
}): JSX.Element | undefined
export const make: typeof PostFeedReason
