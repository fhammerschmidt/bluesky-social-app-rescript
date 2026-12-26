import {type ModerationOpts} from '@bsky/sdk/moderation'

import {
  type ApiThreadItem,
  type PostThreadParams,
  type ThreadItem,
} from '#/state/queries/usePostThread/types'

export function sortAndAnnotateThreadItems(
  thread: ApiThreadItem[],
  {
    threadgateHiddenReplies,
    moderationOpts,
    view,
    skipModerationHandling,
  }: {
    threadgateHiddenReplies: Set<string>
    moderationOpts: ModerationOpts
    view: PostThreadParams['view']
    /**
     * Set to `true` in cases where we already know the moderation state of the
     * post e.g. when fetching additional replies from the server. This will
     * prevent additional sorting or nested-branch truncation, and all replies,
     * regardless of moderation state, will be included in the resulting
     * `threadItems` array.
     */
    skipModerationHandling?: boolean
  },
): {threadItems: ThreadItem[]; otherThreadItems: ThreadItem[]}

export {
  buildThread,
  getBranch,
} from '#/state/queries/usePostThread/ThreadQueryAssembly'
