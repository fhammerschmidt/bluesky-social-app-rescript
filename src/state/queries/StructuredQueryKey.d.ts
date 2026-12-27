import {type QueryClient, type QueryKey} from '@tanstack/react-query'

import {type StructuredQueryKey} from './util'
export function createQueryKey<T extends Record<string, unknown>>(
  root: string,
  args: T,
  options?: {persistedVersion?: number},
): StructuredQueryKey<T>
export function isQueryPersisted(
  queryKey: QueryKey,
): queryKey is StructuredQueryKey<Record<string, unknown>>
export function truncateAndInvalidate(
  queryClient: QueryClient,
  queryKey: QueryKey,
): Promise<void>
