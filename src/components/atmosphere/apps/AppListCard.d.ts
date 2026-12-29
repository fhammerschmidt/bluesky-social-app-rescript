import {type ReactNode} from 'react'

import {type AppMetric} from '#/components/atmosphere/apps/AtmosphereAppMetric'
import {type app} from '#/lexicons'

export function AppListCard(props: {
  app: app.bsky.unspecced.getAtmosphereApps.AppCard
  metric: AppMetric
  rank?: number
}): ReactNode
