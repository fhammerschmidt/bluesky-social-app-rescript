import {type ComponentType} from 'react'

import {type CommonNavigatorParams} from '#/lib/routes/types'
import {type app} from '#/lexicons'

export const StarterPackHeader: ComponentType<{
  starterPack: app.bsky.graph.defs.StarterPackView
  routeParams: CommonNavigatorParams['StarterPack']
  onOpenShareDialog: () => void
}>
export const make: typeof StarterPackHeader
