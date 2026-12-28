import {type ReactNode} from 'react'

import {type AppMetric} from '#/components/atmosphere/apps/AtmosphereAppMetric'
import {type DialogOuterProps} from '#/components/Dialog'
import {type app} from '#/lexicons'

export function AppDialog(props: {
  control: DialogOuterProps['control']
  app: app.bsky.unspecced.getAtmosphereApps.AppCard
  metric: AppMetric
}): ReactNode
