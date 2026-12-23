import {type ComponentProps, type ReactNode} from 'react'
import {
  type GestureResponderEvent,
  type StyleProp,
  type ViewStyle,
} from 'react-native'

import {type ViewStyleProp} from '#/alf'
import * as Button from '#/components/Button'
import {type LinkProps} from '#/components/Link'

export function Container(props: {children: ReactNode}): ReactNode
export function Group(props: {
  children: ReactNode
  destructive?: boolean
  iconInset?: boolean
  style?: StyleProp<ViewStyle>
  contentContainerStyle?: StyleProp<ViewStyle>
}): ReactNode
export function Item(props: {
  children?: ReactNode
  destructive?: boolean
  iconInset?: boolean
  style?: StyleProp<ViewStyle>
}): ReactNode
export function LinkItem(
  props: Omit<LinkProps, Button.UninheritableButtonProps> & {
    contentContainerStyle?: StyleProp<ViewStyle>
    destructive?: boolean
    chevronColor?: string
  },
): ReactNode
export function PressableItem(
  props: Omit<Button.ButtonProps, Button.UninheritableButtonProps> & {
    contentContainerStyle?: StyleProp<ViewStyle>
    destructive?: boolean
  },
): ReactNode
export function ItemIcon(
  props: Omit<ComponentProps<typeof Button.ButtonIcon>, 'position'> & {
    color?: string
  },
): ReactNode
export function ItemText(
  props: ComponentProps<typeof Button.ButtonText>,
): ReactNode
export function Divider(props: ViewStyleProp): ReactNode
export function Chevron(props: {color?: string}): ReactNode
export function BadgeText(props: {
  children: ReactNode
  style?: StyleProp<ViewStyle>
}): ReactNode
export function BadgeCount(props: {count: number}): ReactNode
export function BadgeButton(props: {
  label: string
  onPress: (evt: GestureResponderEvent) => void
}): ReactNode
