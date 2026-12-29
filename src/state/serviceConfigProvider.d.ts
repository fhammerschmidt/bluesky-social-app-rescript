import {type ReactNode} from 'react'

export function Provider(props: {children: ReactNode}): React.JSX.Element
export const make: typeof Provider
export function useTrendingConfig(): {enabled: boolean}
export function useCheckEmailConfirmed(): boolean
