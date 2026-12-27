import {type JSX, type ReactNode} from 'react'
import {
  type InfiniteData,
  type Query,
  type QueryClient,
  type QueryKey,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'

type Status = 'accepted' | 'request'
type StatusFilter = Status | 'all'
type ReadState = 'all' | 'unread'
type Kind = 'all' | 'group' | 'direct'
type LockStatus = 'unlocked' | 'locked' | 'locked-permanently'
export const RQKEY_ROOT: 'convo-list'
export function RQKEY(
  status: StatusFilter,
  readState?: ReadState,
  kind?: Kind,
  lockStatus?: LockStatus,
  limit?: number,
): readonly [
  'convo-list',
  StatusFilter,
  ReadState,
  Kind,
  LockStatus | undefined,
  number | undefined,
]
export function RQKEY_PARTIAL(
  status: StatusFilter,
  readState?: ReadState,
): string[]
export function convoMatchesQueryKey(
  convo: chat.bsky.convo.defs.ConvoView,
  queryKey: QueryKey,
): boolean
export function convoListQueryPredicate(
  convo: chat.bsky.convo.defs.ConvoView,
): (query: Query) => boolean
export function useListConvosQuery(args?: {
  enabled?: boolean
  status?: Status
  readState?: ReadState
  kind?: Kind
  limit?: number
  lockStatus?: LockStatus
}): UseInfiniteQueryResult<
  InfiniteData<chat.bsky.convo.listConvos.$OutputBody>,
  Error
>
export function ListConvosProvider(props: {children: ReactNode}): JSX.Element
export function ListConvosProviderInner(props: {
  children: ReactNode
}): JSX.Element
export function useUnreadMessageCount(): {
  count: number
  numUnread?: string
  hasNew: boolean
}
export type ConvoListQueryData = {
  pageParams: Array<string | undefined>
  pages: Array<chat.bsky.convo.listConvos.$OutputBody>
}
export function useOnMarkAsRead(): (chatId: string) => void
export function optimisticDelete(
  chatId: string,
  old?: ConvoListQueryData,
): ConvoListQueryData | undefined
export function getConvoFromQueryData(
  chatId: string,
  old: ConvoListQueryData,
): chat.bsky.convo.defs.ConvoView | null
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<chat.bsky.actor.defs.ProfileViewBasic, void>
