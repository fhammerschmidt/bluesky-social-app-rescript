import {type WidenPrimitives} from '@growthbook/growthbook-react'
import type {ReactElement, ReactNode} from 'react'

import {Logger} from '#/logger'
import type {Metrics} from '#/analytics/AnalyticsMetrics'
import {Features, init, refresh} from '#/analytics/features'
import type {MergeableMetadata, Metadata} from '#/analytics/metadata'
export * as utils from '#/analytics/AnalyticsUtils'
export {Features}
export type {Metrics}
export const features: {init: typeof init; refresh: typeof refresh}

type LoggerType = {
  debug: Logger['debug']
  info: Logger['info']
  log: Logger['log']
  warn: Logger['warn']
  error: Logger['error']
  /**
   * Clones the existing logger and overrides the `context` value. Existing
   * metadata is inherited.
   *
   * ```ts
   * const ax = useAnalytics()
   * const logger = ax.logger.useChild(ax.logger.Context.Notifications)
   * ```
   */
  useChild: (context: Exclude<Logger['context'], undefined>) => LoggerType
  Context: typeof Logger.Context
}
export type AnalyticsContextType = {
  metadata: Metadata
  logger: LoggerType
  metric: <E extends keyof Metrics>(
    event: E,
    payload: Metrics[E],
    metadata?: MergeableMetadata,
  ) => void
  features: typeof Features & {
    enabled(feature: Features): boolean
    getValue<T>(feature: Features, defaultValue: T): WidenPrimitives<T>
  }
}
export type AnalyticsBaseContextType = Omit<AnalyticsContextType, 'features'>

export function AnalyticsContext(props: {
  children: ReactNode
  metadata?: MergeableMetadata
}): ReactElement
export function AnalyticsFeaturesContext(props: {
  children: ReactNode
}): ReactElement
export function useAnalyticsBase(): AnalyticsBaseContextType
export function useAnalytics(): AnalyticsContextType
export const setupDeviceId: Promise<string>
