import {type ReactNode} from 'react'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useInAppBrowser(): boolean | undefined
export function useSetInAppBrowser(): (value: boolean | undefined) => void
