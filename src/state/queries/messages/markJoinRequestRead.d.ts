import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseInfiniteQueryResult,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoCacheSnapshot} from './utils/convoCache'
export function useMarkJoinRequestsRead(
  convoId: string | undefined,
): UseMutationResult<void, Error, void, ConvoCacheSnapshot | undefined>
