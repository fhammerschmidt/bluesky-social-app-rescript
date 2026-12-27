import {type MessageDescriptor} from '@lingui/core'

import {type AuthorFilter} from '#/state/queries/LegacyPostFeedQuery'
import {type useTheme} from '#/alf'
import {type app} from '#/lexicons'
import {type FeedRow as LegacyRow} from './LegacyPostFeed'

export type Context = {
  renderEmptyState: () => React.ReactElement
  isPageFillLimited: boolean
  feed: string
  error?: Error
  onPressTryAgain: () => void
  savedFeedConfig?: app.bsky.actor.defs.SavedFeed
  translate: (descriptor: MessageDescriptor) => string
  onPressRetryLoadMore: () => void
  feedType: string
  feedUriOrActorDid?: string
  feedTab?: AuthorFilter
  feedCacheKey?: 'discover' | 'explore'
  onPressShowLess: (interaction: app.bsky.feed.defs.Interaction) => void
  theme: ReturnType<typeof useTheme>
}
export function renderLegacy(
  context: Context,
  row: LegacyRow,
  rowIndex: number,
): React.ReactNode
export function renderFooter(props: {
  isFetchingNextPage: boolean
  shouldRenderPageFillLimit: boolean
  shouldRenderEndOfFeed: boolean
  renderEndOfFeed?: () => React.ReactElement
  headerOffset: number
  bottomBarOffset: number
}): React.ReactElement
