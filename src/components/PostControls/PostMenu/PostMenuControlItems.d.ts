import {type Shadow} from '#/state/cache/postShadow'
import {type app} from '#/lexicons'
export declare function PostMenuControlItems(props: {
  post: Shadow<app.bsky.feed.defs.PostView>
  logContext: 'FeedItem' | 'PostThreadItem' | 'Post' | 'ImmersiveVideo'
}): React.ReactNode
export declare const make: typeof PostMenuControlItems
