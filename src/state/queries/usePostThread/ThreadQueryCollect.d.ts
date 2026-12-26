import {type ModerationOpts} from '@bsky/sdk/moderation'

import {
  type ApiThreadItem,
  type ThreadItem,
  type TraversalMetadata,
} from '#/state/queries/usePostThread/types'

export function collectThreadRows(
  thread: ApiThreadItem[],
  options: {
    threadgateHiddenReplies: Set<string>
    moderationOpts: ModerationOpts
    skipModerationHandling?: boolean
  },
): {
  threadItems: ThreadItem[]
  otherThreadItems: ThreadItem[]
  metadatas: Map<string, TraversalMetadata>
}
