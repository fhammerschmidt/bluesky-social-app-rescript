import {type I18n} from '@lingui/core'

export type DateDiffFormat = 'long' | 'short'
type DateInput = number | string | Date
type DateDiff = {
  value: number
  unit: 'now' | 'second' | 'minute' | 'hour' | 'day' | 'month'
  earlier: Date
  later: Date
}

export function useGetTimeAgo(options?: {
  future?: boolean
}): (
  earlier: DateInput,
  later: DateInput,
  options?: {format: DateDiffFormat},
) => string
export function dateDiff(
  earlier: DateInput,
  later: DateInput,
  rounding?: 'up' | 'down',
): DateDiff
export function formatDateDiff(options: {
  diff: DateDiff
  format?: DateDiffFormat
  i18n: I18n
}): string
export function formatTimeAgo(i18n: I18n, timestamp: string): string
