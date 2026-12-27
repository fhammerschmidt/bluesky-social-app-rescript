type fillPage<'item> = {cursor: option<string>, slices: array<{items: array<'item>}>}
let hasReachedPageFillLimit: (option<array<fillPage<'item>>>, float) => bool

type query = {
  data?: {pageParams: array<unknown>},
  isLoading: bool,
  isRefetching: bool,
  isFetchingNextPage: bool,
  hasNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
}

let useAutoPagination: (query, float, float) => unit
