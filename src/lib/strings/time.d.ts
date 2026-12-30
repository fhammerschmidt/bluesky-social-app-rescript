import {type I18n} from '@lingui/core'

export function formatDateTime(
  i18n: I18n,
  date: number | string | Date,
  options: Intl.DateTimeFormatOptions,
): string

export function niceDate(
  i18n: I18n,
  date: number | string | Date,
  dateStyle?: 'short' | 'medium' | 'long' | 'full' | 'dot separated',
  timeStyle?: 'short' | 'medium' | 'long' | 'full' | 'none',
): string

export function getAge(birthDate: Date): number
export function getDateAgo(years: number): Date
export function simpleAreDatesEqual(a: Date, b: Date): boolean
