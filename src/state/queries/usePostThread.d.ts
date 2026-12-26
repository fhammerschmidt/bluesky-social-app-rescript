import {type UseQueryResult} from '@tanstack/react-query'

import {
  type ThreadSortOption,
  type ThreadViewOption,
} from '#/state/queries/preferences/useThreadPreferences'
import {type PostThreadContextType} from '#/state/queries/usePostThread/context'
import {
  type ApiThreadItem,
  type ThreadItem,
  type UsePostThreadQueryResult,
} from '#/state/queries/usePostThread/types'

export type {PostThreadContextType} from '#/state/queries/usePostThread/context'
export {
  PostThreadContextProvider,
  usePostThreadContext,
} from '#/state/queries/usePostThread/context'
export {useUpdatePostThreadThreadgateQueryCache} from '#/state/queries/usePostThread/queryCache'
export {
  createPostThreadOtherQueryKey,
  createPostThreadQueryKey,
  postThreadQueryKeyRoot,
} from '#/state/queries/usePostThread/ThreadQueryKeys'
export type * from '#/state/queries/usePostThread/types'

export function usePostThread(options: {anchor?: string}): {
  context: PostThreadContextType
  state: {
    isFetching: boolean
    isPlaceholderData: boolean
    error: Error | null
    sort: ThreadSortOption
    view: ThreadViewOption
    otherItemsVisible: boolean
  }
  data: {
    items: ThreadItem[]
    threadgate: UsePostThreadQueryResult['threadgate']
  }
  actions: {
    insertReplies: (parentUri: string, posts: ApiThreadItem[]) => void
    refetch: UseQueryResult<UsePostThreadQueryResult>['refetch']
    setSort: (sort: string) => void
    setView: (view: ThreadViewOption) => void
  }
}
