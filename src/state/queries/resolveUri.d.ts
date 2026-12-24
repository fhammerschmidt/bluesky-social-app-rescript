import {type AtUriString} from '@atproto/syntax'
import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

export function RQKEY(didOrHandle: string): string[]
export function useResolveUriQuery(
  uri: string | undefined,
): UseQueryResult<{did: string; uri: AtUriString}>
export function useResolveDidQuery(
  didOrHandle: string | undefined,
): UseQueryResult<string>
export function precacheResolvedUri(
  queryClient: QueryClient,
  handle: string,
  did: string,
): void
