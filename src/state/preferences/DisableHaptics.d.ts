import {type ReactNode} from 'react'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useHapticsDisabled(): boolean
export function useSetHapticsDisabled(): (value: boolean) => void
