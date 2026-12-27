type AutoPaginationQuery = {
  data?: {pageParams: unknown[]}
  isLoading: boolean
  isRefetching: boolean
  isFetchingNextPage: boolean
  hasNextPage: boolean
  fetchNextPage: () => Promise<unknown>
}

export function hasReachedPageFillLimit(
  pages:
    {cursor: string | undefined; slices: {items: unknown[]}[]}[] | undefined,
  pageSize: number,
): boolean
export function useAutoPagination(
  query: AutoPaginationQuery,
  itemCount: number,
  pageSize: number,
): void
