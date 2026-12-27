import {type ReactNode} from 'react'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useSubtitlesEnabled(): boolean
export function useSetSubtitlesEnabled(): (value: boolean) => void
