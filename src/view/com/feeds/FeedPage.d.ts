import {type JSX} from 'react'

import {type FeedSourceInfo} from '#/state/queries/feedQueries'
import {
  type FeedDescriptor,
  type FeedParams,
} from '#/state/queries/LegacyPostFeedQuery'
import {type app} from '#/lexicons'

export function FeedPage(props: {
  testID?: string
  feed: FeedDescriptor
  feedParams?: FeedParams
  isPageFocused: boolean
  isPageAdjacent: boolean
  renderEmptyState: () => JSX.Element
  renderEndOfFeed?: () => JSX.Element
  savedFeedConfig?: app.bsky.actor.defs.SavedFeed
  feedInfo: FeedSourceInfo
}): JSX.Element
