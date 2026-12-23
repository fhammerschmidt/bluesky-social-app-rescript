import {type useFeaturedGifsQuery} from '#/features/gifPicker/queries'

export declare function useGifPickerData(
  query: string,
  options?: {enabled?: boolean},
): ReturnType<typeof useFeaturedGifsQuery> & {isSearching: boolean}
