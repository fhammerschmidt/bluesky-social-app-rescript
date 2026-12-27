import type {StyleProp, ViewStyle} from 'react-native'
import type {ComponentType, ReactElement, ReactNode} from 'react'

import type {Props as SVGIconProps} from '#/components/icons/common'
import type {ButtonProps, ButtonTextProps} from '../Button'
export function Root<T extends string>(props: {
  label: string
  type: 'tabs' | 'radio'
  size?: 'small' | 'large'
  value: T
  onChange: (value: T) => void
  children: ReactNode
  style?: StyleProp<ViewStyle>
  accessibilityHint?: string
}): ReactElement
export function Item(
  props: {value: string; children: ReactNode} & Omit<ButtonProps, 'children'>,
): ReactElement
export function ItemText(props: ButtonTextProps): ReactElement
export function ItemIcon(props: {
  icon: ComponentType<SVGIconProps>
}): ReactElement
