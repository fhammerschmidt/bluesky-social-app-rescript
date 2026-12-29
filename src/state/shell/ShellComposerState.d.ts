import {type ModerationDecision} from '@bsky/sdk/moderation'

import {type app} from '#/lexicons'

export interface ComposerOptsPostRef {
  uri: string
  cid: string
  text: string
  langs?: string[]
  author: app.bsky.actor.defs.ProfileViewBasic
  embed?: app.bsky.feed.defs.PostView['embed']
  moderation?: ModerationDecision
}

export type OnPostSuccessData =
  | {
      replyToUri?: string
      posts: app.bsky.unspecced.getPostThreadV2.ThreadItem[]
    }
  | undefined

export type ComposerLogContext =
  | 'Fab'
  | 'PostReply'
  | 'QuotePost'
  | 'ProfileFeed'
  | 'Deeplink'
  | 'Hashtag'
  | 'Other'

export interface ComposerOpts {
  replyTo?: ComposerOptsPostRef
  onPost?: (postUri: string | undefined) => void
  onPostSuccess?: (data: OnPostSuccessData) => void
  quote?: app.bsky.feed.defs.PostView
  /**
   * A post to quote by at-uri, for callers that only have the URI. Unlike
   * `quote`, the composer fetches and checks the post itself, and drops the
   * quote if it can't be loaded or quoted.
   */
  quoteUri?: string
  mention?: string // handle of user to mention
  text?: string
  topic?: app.bsky.feed.post.Topic
  imageUris?: {uri: string; width: number; height: number; altText?: string}[]
  videoUri?: {uri: string; width: number; height: number}
  openGallery?: boolean
  logContext?: ComposerLogContext
  /**
   * A post of the viewer's to edit. Opens the edit composer instead, and the
   * other options are ignored.
   */
  editPost?: app.bsky.feed.defs.PostView
}

export function Provider(props: React.PropsWithChildren<{}>): React.JSX.Element
export function useComposerState(): ComposerOpts | undefined
export function useComposerControls(): {closeComposer: () => boolean}
/** @deprecated use #/lib/hooks/useOpenComposer instead */
export function useOpenComposer(): {openComposer: (opts: ComposerOpts) => void}
