import {type JSX, type ReactNode} from 'react'
type Context = {
  currentConvoId: string | undefined
  setCurrentConvoId: (convoId: string | undefined) => void
}
export function useCurrentConvoId(): Context
export function CurrentConvoIdProvider(props: {
  children: ReactNode
}): JSX.Element
