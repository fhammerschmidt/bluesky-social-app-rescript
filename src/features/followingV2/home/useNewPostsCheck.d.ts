export const FOCUS_CHECK_AFTER: number
export const RETURN_STALE_AFTER: number
export type NewPostsCheckTrigger = 'focus' | 'return' | 'interval'
export function useNewPostsCheck<T>(props: {
  topFetchedAt: number | undefined
  isEmpty: boolean
  isActive: boolean
  isBusy: boolean
  interval?: number
  check: (
    trigger: NewPostsCheckTrigger,
  ) => Promise<T | false | null | undefined>
  onFound: (result: T, trigger: NewPostsCheckTrigger) => void
}): void
