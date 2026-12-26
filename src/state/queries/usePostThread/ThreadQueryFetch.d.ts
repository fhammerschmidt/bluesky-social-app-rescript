import {
  type QueryClient,
  type QueryFunctionContext,
} from '@tanstack/react-query'

import {
  type ThreadSortOption,
  type ThreadViewOption,
} from '#/state/queries/preferences/useThreadPreferences'
import {type useAppviewClient} from '#/state/session'
import {type app} from '#/lexicons'
import {type UsePostThreadQueryResult} from './types'

export function fetch(
  queryClient: QueryClient,
  client: ReturnType<typeof useAppviewClient>,
  anchor: string | undefined,
  view: ThreadViewOption,
  below: number,
  sort: ThreadSortOption,
  context: QueryFunctionContext,
): Promise<UsePostThreadQueryResult>
export function placeholderData(
  queryClient: QueryClient,
  anchor: string | undefined,
): UsePostThreadQueryResult | undefined
export function select(data: UsePostThreadQueryResult): UsePostThreadQueryResult
export function fetchOther(
  client: ReturnType<typeof useAppviewClient>,
  anchor: string | undefined,
): Promise<app.bsky.unspecced.getPostThreadOtherV2.$OutputBody>
