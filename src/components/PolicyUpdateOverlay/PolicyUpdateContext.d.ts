import {type PropsWithChildren} from 'react'

import {type PolicyUpdateState} from './usePolicyUpdateState'

export function usePolicyUpdateContext(): {
  state: PolicyUpdateState
  setIsReadyToShowOverlay: () => void
}
export function Provider(props: PropsWithChildren): React.JSX.Element
