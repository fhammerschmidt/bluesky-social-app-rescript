import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {
  type LinkResolvers,
  type ResolvedLink,
  type resolveGif,
} from '#/lib/api/resolve'
import {type Gif} from '#/features/gifPicker/types'

type ResolvedGif = Awaited<ReturnType<typeof resolveGif>>
export const RQKEY_LINK_ROOT: string
export function RQKEY_LINK(url: string): string[]
export const RQKEY_GIF_ROOT: string
export function RQKEY_GIF(url: string): string[]
export function resolveLinkQueryOptions(
  clients: LinkResolvers,
  url: string,
): {
  staleTime: number
  queryKey: string[]
  queryFn: () => Promise<ResolvedLink>
}
export function useResolveLinkQuery(url: string): UseQueryResult<ResolvedLink>
export function fetchResolveLinkQuery(
  queryClient: QueryClient,
  clients: LinkResolvers,
  url: string,
): Promise<ResolvedLink>
export function precacheResolveLinkQuery(
  queryClient: QueryClient,
  url: string,
  resolvedLink: ResolvedLink,
): void
export function useResolveGifQuery(gif: Gif): UseQueryResult<ResolvedGif>
export function fetchResolveGifQuery(
  queryClient: QueryClient,
  gif: Gif,
): Promise<ResolvedGif>
