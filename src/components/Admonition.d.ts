import {type StyleProp, type ViewStyle} from 'react-native'

import {type ButtonProps} from '#/components/Button'
import {type TextProps} from '#/components/Typography'

type Kind = 'info' | 'tip' | 'warning' | 'error' | 'apology'
type ViewProps = {children: React.ReactNode; style?: StyleProp<ViewStyle>}
export function Icon(): React.ReactNode
export function Content(props: ViewProps): React.ReactNode
export function Text(
  props: Pick<TextProps, 'children' | 'style'>,
): React.ReactNode
export function Button(
  props: Omit<ButtonProps, 'size' | 'variant'>,
): React.ReactNode
export function Row(props: ViewProps): React.ReactNode
export function Outer(props: ViewProps & {type?: Kind}): React.ReactNode
export function Admonition(props: {
  children: TextProps['children']
  type?: Kind
  style?: StyleProp<ViewStyle>
}): React.ReactNode
