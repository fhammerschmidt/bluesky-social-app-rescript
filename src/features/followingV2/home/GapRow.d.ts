import {type JSX} from 'react'

import {type GapFillOutcome} from './queries/postFeed'
export function GapRow(props: {
  isOpen: boolean
  onFill: () => Promise<GapFillOutcome>
  hideTopBorder?: boolean
}): JSX.Element
export const make: typeof GapRow
