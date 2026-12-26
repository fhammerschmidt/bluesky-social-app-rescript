import {type ComponentType, type ReactElement, type ReactNode} from 'react'

import {type Props as SVGIconProps} from '#/components/icons/common'
export function Panel(props: {
  children: ReactNode
  active?: boolean
  adjacent?: 'leading' | 'trailing' | 'both'
}): ReactElement
export function PanelText(props: {
  children: ReactNode
  icon?: ComponentType<SVGIconProps>
}): ReactElement
export function PanelIcon(props: {
  icon: ComponentType<SVGIconProps>
}): ReactElement
export function PanelGroup(props: {children: ReactNode}): ReactElement
