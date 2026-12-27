import {type ReactNode} from 'react'
export function Provider(props: {children: ReactNode}): ReactNode
export function useHasCheckedForStarterPack(): boolean | undefined
export function useSetHasCheckedForStarterPack(): (value: boolean) => void
