import {type RichText} from '@bsky/sdk/richtext'

import {type ThreadItemPostNumbering} from '#/screens/PostThread/components/ThreadItemPostNumber'
import {type app} from '#/lexicons'

export interface Colors {
  background: string
  text: string
  muted: string
  hairline: string
  link: string
  outline: string
}
export interface QuotedPost {
  author: app.bsky.actor.defs.ProfileViewBasic
  richText: RichText
  numbering: ThreadItemPostNumbering
  view: app.bsky.feed.defs.PostView
}
export type UnavailableQuote = 'deleted' | 'blocked' | 'removed'
export function getStoryEmbed(post: app.bsky.feed.defs.PostView): {
  media?: NonNullable<app.bsky.feed.defs.PostView['embed']>
  quoted?: QuotedPost
  unavailable?: UnavailableQuote
}
export function getStoryPhotos(
  embed: unknown,
): app.bsky.embed.images.ViewImage[] | undefined
export function getImageUrls(post: app.bsky.feed.defs.PostView): string[]
export function usePrefetchedImages(post: app.bsky.feed.defs.PostView): boolean
