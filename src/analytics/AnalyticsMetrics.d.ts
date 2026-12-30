import {type MetricsClient} from './metrics/MetricsClient'
import {type Events} from './metrics/types'
export type {Events as Metrics} from './metrics/types'
export const metrics: MetricsClient<Events>
export function toClout(n: number | null | undefined): number | undefined
