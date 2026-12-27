import {type AtUri} from '@atproto/syntax'

import {type app} from '#/lexicons'
export function didOrHandleUriMatches(
  atUri: AtUri,
  record: {uri: string; author: app.bsky.actor.defs.ProfileViewBasic},
): boolean
export function getEmbeddedPost(
  v: unknown,
): app.bsky.embed.record.ViewRecord | undefined
export function embedViewRecordToPostView(
  v: app.bsky.embed.record.ViewRecord,
): app.bsky.feed.defs.PostView
