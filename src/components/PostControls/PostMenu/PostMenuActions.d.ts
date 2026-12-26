import {type MessageDescriptor} from '@lingui/core'

import {type NavigationProp} from '#/lib/routes/types'
import {type usePostDeleteMutation} from '#/state/queries/post'
import {type useToggleQuoteDetachmentMutation} from '#/state/queries/postgate'
import {type getMaybeDetachedQuoteEmbed} from '#/state/queries/postgate/PostgateEmbeds'
import {type useToggleReplyVisibilityMutation} from '#/state/queries/threadgate'
import {type SessionAccount} from '#/state/session'
import {type useAnalytics} from '#/analytics'
import {
  type useFeedFeedbackContext,
  type useFeedItemFeedback,
} from '#/features/feedFeedback/FeedFeedback'
import {type app} from '#/lexicons'

type Translator = (descriptor: MessageDescriptor) => string
type Queue = () => Promise<unknown>
type Analytics = ReturnType<typeof useAnalytics>
type MetricContext = {
  analytics: Analytics
  postUri: string
  postAuthor: app.bsky.actor.defs.ProfileViewBasic
  logContext: 'FeedItem' | 'PostThreadItem' | 'Post' | 'ImmersiveVideo'
  feedFeedback: ReturnType<typeof useFeedFeedbackContext>
}
export function makeDelete(
  translate: Translator,
  mutate: ReturnType<typeof usePostDeleteMutation>['mutateAsync'],
  postUri: string,
  navigation: NavigationProp,
  account: SessionAccount | undefined | null,
  isAuthor: boolean,
  postAuthor: app.bsky.actor.defs.ProfileViewBasic,
  href: string,
): () => void
export function makeThreadMute(
  context: MetricContext,
  translate: Translator,
  isMuted: boolean,
  mute: Queue,
  unmute: Queue,
): () => void
export function makeQuoteToggle(
  translate: Translator,
  post: app.bsky.feed.defs.PostView,
  quote: ReturnType<typeof getMaybeDetachedQuoteEmbed>,
  toggle: ReturnType<typeof useToggleQuoteDetachmentMutation>['mutateAsync'],
): () => Promise<void>
export function makeReplyToggle(
  translate: Translator,
  analytics: Analytics,
  rootUri: string,
  postUri: string,
  canHide: boolean,
  isHidden: boolean,
  toggle: ReturnType<typeof useToggleReplyVisibilityMutation>['mutateAsync'],
): () => Promise<void>
export function makeBlock(
  context: MetricContext,
  translate: Translator,
  feedItem: ReturnType<typeof useFeedItemFeedback>,
  block: Queue,
): () => Promise<void>
export function makeMute(
  context: MetricContext,
  translate: Translator,
  feedItem: ReturnType<typeof useFeedItemFeedback>,
  mute: Queue,
  unmute: Queue,
): () => Promise<void>
