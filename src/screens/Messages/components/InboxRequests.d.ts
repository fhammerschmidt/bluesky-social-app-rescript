import {type ReactNode} from 'react'

export function InboxRequests(props: {
  count: number
  variant?: 'ghost' | 'solid'
  action?: 'push' | 'navigate'
}): ReactNode
