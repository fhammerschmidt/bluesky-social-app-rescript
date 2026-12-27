export type StructuredQueryKey<T extends Record<string, unknown>> = readonly [
  string,
  T,
  {
    persistedVersion?: number
  },
]

export {hasReachedPageFillLimit, useAutoPagination} from './QueryPagination'
export {
  didOrHandleUriMatches,
  embedViewRecordToPostView,
  getEmbeddedPost,
} from './QueryPostViews'
export {
  createQueryKey,
  isQueryPersisted,
  truncateAndInvalidate,
} from './StructuredQueryKey'
