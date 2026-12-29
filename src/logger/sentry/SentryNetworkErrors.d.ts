import {type ErrorEvent} from '@sentry/react-native'
export function isExpectedSentryNetworkError(value: unknown): boolean
export function dropExpectedNetworkErrors(
  event: ErrorEvent,
  hint: {originalException?: unknown},
): ErrorEvent | null
