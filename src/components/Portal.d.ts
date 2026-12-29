import {type PropsWithChildren, type ReactNode} from 'react'

type Group = {
  Provider: (props: PropsWithChildren) => React.JSX.Element
  Outlet: () => ReactNode
  Portal: (props: PropsWithChildren) => ReactNode
}
export function createPortalGroup(): Group
export const Provider: Group['Provider']
export const Outlet: Group['Outlet']
export const Portal: Group['Portal']
export const make: Group['Portal']
