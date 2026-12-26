import {type Insets} from 'react-native'
import {type RichText as RichTextAPI} from '@bsky/sdk/richtext'

import {type Shadow} from '#/state/cache/postShadow'
import {type ThreadItemPostNumbering} from '#/screens/PostThread/components/ThreadItemPostNumber'
import {type app} from '#/lexicons'
export declare function ShareMenuButton(props: {
  testID: string
  post: Shadow<app.bsky.feed.defs.PostView>
  big?: boolean
  record: app.bsky.feed.post.Main
  richText: RichTextAPI
  timestamp: string
  threadgateRecord?: app.bsky.feed.threadgate.Main
  postNumbering?: ThreadItemPostNumbering
  onShare: () => void
  hitSlop?: Insets
  logContext: 'FeedItem' | 'PostThreadItem' | 'Post' | 'ImmersiveVideo'
}): React.ReactNode
export declare const make: typeof ShareMenuButton
