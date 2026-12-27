import {type ReactElement} from 'react'
export function StepInfo(props: {
  onPressBack: () => void
  isServerError: boolean
  refetchServer: () => void
  isLoadingStarterPack: boolean
}): ReactElement
export const make: typeof StepInfo
