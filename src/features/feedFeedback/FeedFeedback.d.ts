import {type Provider} from 'react'

import {
  type VideoWatchBinding,
  type VideoWatchInteraction,
  type VideoWatchPayload,
} from '#/lib/media/video/videoFeedFeedback'
import {type FeedSourceInfo} from '#/state/queries/feedQueries'
import {type FeedDescriptor} from '#/state/queries/LegacyPostFeedQuery'
import {type app} from '#/lexicons'

export const FEEDBACK_FEEDS: string[]
export const THIRD_PARTY_ALLOWED_INTERACTIONS: Set<
  app.bsky.feed.defs.Interaction['event']
>
export type UnspeccedInteractionPayload =
  | {type: 'save'}
  | {type: 'unsave'}
  | {type: 'hide'}
  | {type: 'blockAuthor'}
  | {type: 'muteAuthor'}
  | {type: 'unmuteAuthor'}
  | {type: 'report'; reason?: string}
  | VideoWatchPayload
export function unspeccedInteraction(props: {
  item: app.bsky.feed.defs.Interaction['item']
  feedContext: string | undefined
  reqId: string | undefined
  payload: UnspeccedInteractionPayload
}): app.bsky.feed.defs.Interaction
export type FeedFeedbackViewContext = 'feed' | 'thread'
export type StateContext = {
  enabled: boolean
  onItemSeen: (item: unknown) => void
  sendInteraction: (interaction: app.bsky.feed.defs.Interaction) => void
  sendVideoWatch?: (interaction: VideoWatchInteraction) => void
  feedDescriptor: FeedDescriptor | undefined
  feedSourceInfo: FeedSourceInfo | undefined
}
export function useFeedFeedback(
  feedSourceInfo: FeedSourceInfo | undefined,
  hasSession: boolean,
  viewContext: FeedFeedbackViewContext,
): StateContext & {sendVideoWatch: (interaction: VideoWatchInteraction) => void}
export function useFeedFeedbackCore(props: {
  feedUri: string | undefined
  feedDid: string | undefined
  enabled: boolean
  viewContext: FeedFeedbackViewContext
}): {
  enabled: boolean
  sendInteraction: (interaction: app.bsky.feed.defs.Interaction) => void
  sendVideoWatch: (interaction: VideoWatchInteraction) => void
}
export const FeedFeedbackProvider: Provider<StateContext>
export function useFeedFeedbackContext(): StateContext
export type FeedItem = {
  uri: app.bsky.feed.defs.Interaction['item']
  authorDid: string
  feedContext: string | undefined
  reqId: string | undefined
  via: {uri: string; cid: string} | undefined
}
export function repostVia(reason: unknown): FeedItem['via']
export const FeedItemProvider: Provider<FeedItem | undefined>
export function useFeedItemFeedback(): {
  item: FeedItem | undefined
  feedDescriptor: FeedDescriptor | undefined
  send: (event: app.bsky.feed.defs.Interaction['event']) => void
  sendUnspecced: (payload: UnspeccedInteractionPayload) => void
}
export function useVideoWatchBinding(): VideoWatchBinding
export function isDiscoverFeed(feed?: FeedDescriptor): boolean
export function isTrendingFeed(feed?: FeedDescriptor): boolean
