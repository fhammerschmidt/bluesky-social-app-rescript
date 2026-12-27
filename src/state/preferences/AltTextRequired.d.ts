import {type ReactNode} from 'react'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useRequireAltTextEnabled(): boolean
export function useSetRequireAltTextEnabled(): (value: boolean) => void
