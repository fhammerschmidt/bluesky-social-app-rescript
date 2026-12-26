import {type AtUriString} from '@atproto/syntax'
import {type UseMutationResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export {
  createPostgateQueryKey,
  usePostgateQuery,
  useToggleQuotepostEnabledMutation,
  useWritePostgateMutation,
} from './postgate/PostgateQueries'
export {
  getPostgateRecord,
  upsertPostgate,
  writePostgateRecord,
} from './postgate/PostgateRecordApi'
export function useToggleQuoteDetachmentMutation(): UseMutationResult<
  void,
  Error,
  {
    post: app.bsky.feed.defs.PostView
    quoteUri: AtUriString
    action: 'detach' | 'reattach'
  }
>
