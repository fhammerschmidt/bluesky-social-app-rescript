import {type AtmosphereContent} from '#/components/atmosphere/atmosphereContent'
import {type AtmosphereContentMetricContext} from '#/components/atmosphere/metrics/types'
import {type ActivityCardRow} from './rows'
type Item = Omit<AtmosphereContentMetricContext, 'tab' | 'surface'>
export function getActivityCardMetric(
  row: ActivityCardRow,
  content: AtmosphereContent,
  position: number,
  activityGroupPosition?: number,
): Item | undefined
export function getActivityImpressions(
  row: ActivityCardRow,
  position: number,
): Item[]
