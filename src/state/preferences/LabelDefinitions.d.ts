import type {InterpretedLabelValueDefinition} from '@bsky/sdk/moderation'
import type {ReactNode} from 'react'

import type {app} from '#/lexicons'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useLabelDefinitions(): {
  labelDefs: Record<string, InterpretedLabelValueDefinition[]>
  labelers: app.bsky.labeler.defs.LabelerViewDetailed[]
}
