import {logger} from '#/logger'

// Keep the native JS catch until ReScript can inspect arbitrary rejection values
// without wrapping/reinterpreting them as OCaml exceptions.
export async function refreshList(
  refetch: () => Promise<unknown>,
  setRefreshing: (refreshing: boolean) => void,
  message: string,
  errorKey: 'message' | 'error' = 'message',
) {
  setRefreshing(true)
  try {
    await refetch()
  } catch (err) {
    logger.error(message, {[errorKey]: err})
  }
  setRefreshing(false)
}

export async function loadNextPage(
  fetchNextPage: () => Promise<unknown>,
  skip: boolean,
  message: string,
  errorKey: 'message' | 'error' = 'message',
) {
  if (skip) return
  try {
    await fetchNextPage()
  } catch (err) {
    logger.error(message, {[errorKey]: err})
  }
}
