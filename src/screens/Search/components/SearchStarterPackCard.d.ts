import {type ReactElement} from 'react'

import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
export function StarterPackCard(props: {
  view: app.bsky.graph.defs.StarterPackView
  onPress?: () => void
}): ReactElement | null
export function AvatarStack(props: {
  profiles: bsky.profile.AnyProfileView[]
  numPending: number
  total?: number
}): ReactElement
export function StarterPackCardSkeleton(): ReactElement
