import {type Insets} from 'react-native'
import {type RichText as RichTextAPI} from '@bsky/sdk/richtext'

import {type Shadow} from '#/state/cache/postShadow'
import {type app} from '#/lexicons'
export declare function PostMenuButton(props: {
  testID: string
  post: Shadow<app.bsky.feed.defs.PostView>
  big?: boolean
  record: app.bsky.feed.post.Main
  richText: RichTextAPI
  timestamp: string
  threadgateRecord?: app.bsky.feed.threadgate.Main
  onShowLess?: (interaction: app.bsky.feed.defs.Interaction) => void
  hitSlop?: Insets
  logContext: 'FeedItem' | 'PostThreadItem' | 'Post' | 'ImmersiveVideo'
  forceGoogleTranslate: boolean
  /**
   * Adds repost, quote, share and save to the top of the menu, for surfaces
   * that don't render the full `PostControls`, e.g. notification rows.
   */
  includeControls?: boolean
}): React.ReactNode
export declare const make: typeof PostMenuButton
