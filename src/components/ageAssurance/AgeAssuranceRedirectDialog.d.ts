import {type ReactElement} from 'react'

import {type StatefulControl} from '#/components/dialogs/GlobalDialogControls'
export type AgeAssuranceRedirectDialogState = {
  result: 'success' | 'unknown'
  actorDid: string
}
export function parseAgeAssuranceRedirectDialogState(state?: {
  result?: string
  actorDid?: string
}): AgeAssuranceRedirectDialogState | undefined
export function useAgeAssuranceRedirectDialogControl(): StatefulControl<AgeAssuranceRedirectDialogState>
export function Inner(props: {
  optimisticState?: AgeAssuranceRedirectDialogState
}): ReactElement
export function AgeAssuranceRedirectDialog(): ReactElement
