import {
  type AtmosphereAppMetricContext,
  type AtmosphereMetricContext,
} from '#/components/atmosphere/metrics/types'
import {type app} from '#/lexicons'

/** The app card's own part of `AtmosphereAppMetricContext`. */
export type AppMetric = Omit<
  AtmosphereAppMetricContext,
  keyof AtmosphereMetricContext
>

export function getAppMetric(input: {
  app: app.bsky.unspecced.getAtmosphereApps.AppCard
  position: number
  selectedCategory?: string
}): AppMetric
