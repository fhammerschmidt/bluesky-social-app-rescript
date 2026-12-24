import {
  type QueryClient,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

type Pack = app.bsky.graph.defs.StarterPackView
type WriteResult = {uri: string; cid: string}
type KeyArgs = {uri?: string; did?: string; rkey?: string}
type CreateParams = {
  name: string
  description?: string
  profiles: bsky.profile.AnyProfileView[]
  feeds?: app.bsky.feed.defs.GeneratorView[]
}
type EditParams = CreateParams & {
  currentStarterPack: Pack
  currentListItems: app.bsky.graph.defs.ListItemView[]
}
type Callbacks<T> = {
  onSuccess: (data: T) => void
  onError: (error: Error) => void
}
type OptOutVariables = {referenceListOptOut?: string}
type OptOutResult = {
  referenceListOptOut: import('@atproto/syntax').AtUriString | undefined
  didObserveRequestedState: boolean
}
export function useStarterPackQuery(args: KeyArgs): UseQueryResult<Pack>
export function invalidateStarterPack(args: {
  queryClient: QueryClient
  did: string
  rkey: string
}): Promise<void>
export function useReferenceListOptOutMutation(args: {
  starterPack: Pack
  onError: (error: Error) => void
  onSuccess?: (action: 'optOut' | 'undo') => void
}): UseMutationResult<OptOutResult, Error, OptOutVariables, {previous?: Pack}>
export function useCreateStarterPackMutation(
  args: Callbacks<WriteResult>,
): UseMutationResult<WriteResult, Error, CreateParams>
export function useEditStarterPackMutation(
  args: Callbacks<void>,
): UseMutationResult<void, Error, EditParams>
export function useDeleteStarterPackMutation(
  args: Callbacks<void>,
): UseMutationResult<void, Error, {listUri?: string; rkey: string}>
export function precacheStarterPack(
  queryClient: QueryClient,
  starterPack: app.bsky.graph.defs.StarterPackViewBasic | Pack,
): void
