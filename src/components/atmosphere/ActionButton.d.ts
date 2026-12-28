import {
  type ComponentRef,
  type ComponentType,
  type ReactNode,
  type Ref,
} from 'react'
import {
  type StyleProp,
  type TextStyle,
  type View,
  type ViewStyle,
} from 'react-native'

import {type ButtonProps} from '#/components/Button'
import {type Props as SVGIconProps} from '#/components/icons/common'
import {type app} from '#/lexicons'

export function RowSpacer(props: {style?: StyleProp<ViewStyle>}): ReactNode
export function Row(props: {
  style?: StyleProp<ViewStyle>
  children: ReactNode
}): ReactNode

type PillColors = {color: string; backgroundColor: string}
export function Root(
  props: Omit<
    ButtonProps,
    | 'children'
    | 'variant'
    | 'color'
    | 'size'
    | 'shape'
    | 'hoverStyle'
    | 'PressableComponent'
  > & {
    ref?: Ref<ComponentRef<typeof View>>
    variant?: 'filled' | 'ghost'
    active?: boolean
    colors?: PillColors
    children: ReactNode
  },
): ReactNode
export function Icon(props: {
  icon: ComponentType<SVGIconProps>
  motion?: {rest?: StyleProp<ViewStyle>; hovered?: StyleProp<ViewStyle>}
}): ReactNode
export function Text(props: {
  children: ReactNode
  style?: StyleProp<TextStyle>
}): ReactNode
export function Count(props: {children: string}): ReactNode
export function FacePile(props: {
  profiles: app.bsky.actor.defs.ProfileViewBasic[]
  count?: number
}): ReactNode
