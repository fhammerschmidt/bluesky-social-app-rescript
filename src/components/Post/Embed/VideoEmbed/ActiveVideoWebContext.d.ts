import {type ComponentType, type ReactNode} from 'react'

export const Provider: ComponentType<{children: ReactNode}>
export function useActiveVideoWeb(): {
  active: boolean
  setActive: () => void
  currentActiveView: string | null
  sendPosition: (y: number) => void
}
