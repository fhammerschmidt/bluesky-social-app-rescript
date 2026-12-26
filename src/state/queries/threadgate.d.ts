import {
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import {type ThreadgateAllowUISetting} from './threadgate/types'

export * from './threadgate/ThreadgateErrors'
export * from './threadgate/ThreadgatePolicy'
export * from './threadgate/ThreadgateRecordApi'
export type * from './threadgate/types'

export const threadgateRecordQueryKeyRoot: 'threadgate-record'
export function createThreadgateRecordQueryKey(uri: string): string[]
export function useThreadgateRecordQuery(options?: {
  postUri?: string
  initialData?: app.bsky.feed.threadgate.Main
}): UseQueryResult<app.bsky.feed.threadgate.Main | null, Error>
export const threadgateViewQueryKeyRoot: 'threadgate-view'
export function createThreadgateViewQueryKey(uri: string): string[]
export function useThreadgateViewQuery(options?: {
  postUri?: string
  initialData?: app.bsky.feed.defs.ThreadgateView
}): UseQueryResult<app.bsky.feed.defs.ThreadgateView | null, Error>
export function useSetThreadgateAllowMutation(): UseMutationResult<
  void,
  Error,
  {
    postUri: string
    allow: ThreadgateAllowUISetting[]
  },
  unknown
>
export function useToggleReplyVisibilityMutation(): UseMutationResult<
  void,
  Error,
  {
    postUri: string
    replyUri: string
    action: 'hide' | 'show'
  },
  unknown
>
