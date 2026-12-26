import {type $Typed} from '@atproto/lex'
import {type AtUriString} from '@atproto/syntax'

import {type app} from '#/lexicons'

export function createEmbedViewDetachedRecord(input: {
  uri: AtUriString
}): $Typed<app.bsky.embed.record.View>

export function createMaybeDetachedQuoteEmbed(
  input:
    | {
        post: app.bsky.feed.defs.PostView
        quote: app.bsky.feed.defs.PostView
        quoteUri: undefined
        detached: false
      }
    | {
        post: app.bsky.feed.defs.PostView
        quote: undefined
        quoteUri: AtUriString
        detached: true
      },
): app.bsky.embed.record.View | app.bsky.embed.recordWithMedia.View | undefined

export function createEmbedViewRecordFromPost(
  post: app.bsky.feed.defs.PostView,
): $Typed<app.bsky.embed.record.ViewRecord>

export function createEmbedRecordView(input: {
  post: app.bsky.feed.defs.PostView
}): app.bsky.embed.record.View

export function createEmbedRecordWithMediaView(input: {
  post: app.bsky.feed.defs.PostView
  quote: app.bsky.feed.defs.PostView
}): app.bsky.embed.recordWithMedia.View | undefined

export function getMaybeDetachedQuoteEmbed(input: {
  viewerDid: string
  post: app.bsky.feed.defs.PostView
}):
  | {
      embed: app.bsky.embed.record.View | app.bsky.embed.recordWithMedia.View
      uri: AtUriString
      isOwnedByViewer: boolean
      isDetached: boolean
    }
  | undefined
