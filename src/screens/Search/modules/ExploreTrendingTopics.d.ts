import {type ReactElement, type ReactNode} from 'react'

import {type ViewStyleProp} from '#/alf'
import {type app} from '#/lexicons'
export function ExploreTrendingTopics(): ReactElement | null
export function TrendRow(
  props: ViewStyleProp & {
    trend: app.bsky.unspecced.defs.TrendView
    rank: number
    recId?: string
    children?: ReactNode
    onPress?: () => void
  },
): ReactElement
export function useCategoryDisplayName(
  category: app.bsky.unspecced.defs.TrendView['category'],
): string | null
export function TrendingTopicRowSkeleton(): ReactElement
