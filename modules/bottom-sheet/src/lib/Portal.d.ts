import {type ComponentType, type ReactNode} from 'react'
export function createPortalGroup_INTERNAL(): {
  Provider: ComponentType<{children?: ReactNode}>
  Outlet: ComponentType<{}>
  Portal: ComponentType<{children?: ReactNode}>
}
