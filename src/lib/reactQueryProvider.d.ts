import {type ReactNode} from 'react'

export function QueryProvider(props: {
  children: ReactNode
  currentDid: string | undefined
}): React.JSX.Element
export const make: typeof QueryProvider
