import {type QueryClient} from '@tanstack/react-query'

import {
  type createPostThreadOtherQueryKey,
  type createPostThreadQueryKey,
  type PostThreadParams,
} from '#/state/queries/usePostThread/types'
import {type app} from '#/lexicons'

export function createCacheMutator({
  queryClient,
  postThreadQueryKey,
  postThreadOtherQueryKey,
  params,
}: {
  queryClient: QueryClient
  postThreadQueryKey: ReturnType<typeof createPostThreadQueryKey>
  postThreadOtherQueryKey: ReturnType<typeof createPostThreadOtherQueryKey>
  params: Pick<PostThreadParams, 'view'> & {below: number}
}): {
  insertReplies(
    parentUri: string,
    replies: app.bsky.unspecced.getPostThreadV2.ThreadItem[],
  ): void
  deletePost(post: app.bsky.unspecced.getPostThreadV2.ThreadItem): void
}
