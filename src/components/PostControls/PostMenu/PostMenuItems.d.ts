import {type ComponentType} from 'react'
import {type PressableProps, type StyleProp, type ViewStyle} from 'react-native'
import {type RichText as RichTextAPI} from '@bsky/sdk/richtext'

import {type Shadow} from '#/state/cache/postShadow'
import {type app} from '#/lexicons'
export type Props = {
  testID: string
  post: Shadow<app.bsky.feed.defs.PostView>
  record: app.bsky.feed.post.Main
  richText: RichTextAPI
  style?: StyleProp<ViewStyle>
  hitSlop?: PressableProps['hitSlop']
  size?: 'lg' | 'md' | 'sm'
  timestamp: string
  threadgateRecord?: app.bsky.feed.threadgate.Main
  onShowLess?: (interaction: app.bsky.feed.defs.Interaction) => void
  logContext: 'FeedItem' | 'PostThreadItem' | 'Post' | 'ImmersiveVideo'
  forceGoogleTranslate: boolean
  /**
   * Adds repost, quote, share and save to the top of the menu, for surfaces
   * that don't render the full `PostControls`.
   */
  includeControls?: boolean
}
export const PostMenuItems: ComponentType<Props>
export const make: ComponentType<Props>
