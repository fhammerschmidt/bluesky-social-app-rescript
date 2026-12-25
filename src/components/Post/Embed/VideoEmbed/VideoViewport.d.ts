import {type ComponentType, type ReactNode} from 'react'

export const ViewportObserver: ComponentType<{
  children: ReactNode
  sendPosition: (position: number) => void
  isAnyViewActive: boolean
}>
export const OnlyNearScreen: ComponentType<{children: ReactNode}>
