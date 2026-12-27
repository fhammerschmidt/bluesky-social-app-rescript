import {type ReactNode} from 'react'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useAutoplayDisabled(): boolean
export function useSetAutoplayDisabled(): (value: boolean) => void
