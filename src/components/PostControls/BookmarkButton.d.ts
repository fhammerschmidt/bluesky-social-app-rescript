import {type Insets} from 'react-native'

import {type Shadow} from '#/state/cache/postShadow'
import {type BookmarkEntryPoint} from '#/analytics/metrics/types'
import {type app} from '#/lexicons'
type LogContext = 'FeedItem' | 'PostThreadItem' | 'Post' | 'ImmersiveVideo'
export declare function BookmarkButton(props: {
  post: Shadow<app.bsky.feed.defs.PostView>
  big?: boolean
  logContext: LogContext
  hitSlop?: Insets
}): React.ReactNode
export declare const make: typeof BookmarkButton
export declare function usePostBookmark(props: {
  post: Shadow<app.bsky.feed.defs.PostView>
  logContext: LogContext
  entryPoint: BookmarkEntryPoint
}): {isBookmarked: boolean; toggleBookmark: () => Promise<'saved' | undefined>}
