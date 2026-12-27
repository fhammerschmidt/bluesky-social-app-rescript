import {type ReactNode} from 'react'
export function SplitViewProvider(props: {
  children: ReactNode
  side: 'left' | 'right'
}): ReactNode
export function useIsWithinSplitView(): {
  isWithinSplitView: boolean
  isWithinLeftPanel: boolean
  isWithinRightPanel: boolean
}
