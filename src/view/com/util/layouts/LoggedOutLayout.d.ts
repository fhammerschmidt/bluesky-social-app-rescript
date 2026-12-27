import {type ComponentType, type PropsWithChildren} from 'react'
type LoggedOutLayoutProps = PropsWithChildren<{
  leadin: string
  title: string
  description: string
  scrollable?: boolean
}>
export const LoggedOutLayout: ComponentType<LoggedOutLayoutProps>
export const make: ComponentType<LoggedOutLayoutProps>
