import {
  type InfiniteData,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type Gif} from '#/features/gifPicker/types'

type GifPage = {next: string; results: Gif[]}
export declare const RQKEY_ROOT: 'klipy-gif-service'
export declare const RQKEY_FEATURED: string[]
export declare function RQKEY_SEARCH(query: string): string[]
export declare function useFeaturedGifsQuery(options?: {
  enabled?: boolean
}): UseInfiniteQueryResult<InfiniteData<GifPage, unknown>, Error>
export declare function useGifSearchQuery(
  query: string,
  options?: {enabled?: boolean},
): UseInfiniteQueryResult<InfiniteData<GifPage, unknown>, Error>
