import {type ReactNode} from 'react'

import {type AppMetric} from '#/components/atmosphere/apps/AtmosphereAppMetric'
import {type ItemFocusProps} from '#/components/Gallery/GenericGallery'
import {type app} from '#/lexicons'

export const APP_FEATURED_CARD_MIN_HEIGHT: number
export const APP_FEATURED_CARD_WIDTH: number

export function AppFeaturedCard(props: {
  app: app.bsky.unspecced.getAtmosphereApps.AppCard
  metric: AppMetric
  focusProps?: ItemFocusProps
}): ReactNode
