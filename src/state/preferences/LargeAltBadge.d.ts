import {type ReactNode} from 'react'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useLargeAltBadgeEnabled(): boolean | undefined
export function useSetLargeAltBadgeEnabled(): (
  value: boolean | undefined,
) => void
