import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type app} from '#/lexicons'
export function useCanSharePostImage(post: app.bsky.feed.defs.PostView): boolean
export function canSharePostImage(
  post: app.bsky.feed.defs.PostView,
  moderationOpts: ModerationOpts,
): boolean
export function getQuotedPostView(
  post: app.bsky.feed.defs.PostView,
): app.bsky.feed.defs.PostView | undefined
export function getQuotedRecord(
  post: app.bsky.feed.defs.PostView,
): app.bsky.embed.record.ViewRecord | undefined
