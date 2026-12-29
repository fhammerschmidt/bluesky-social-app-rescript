import {
  type LayoutChangeEvent,
  type StyleProp,
  type TextStyle,
  type ViewStyle,
} from 'react-native'
export function Header(props: {
  renderLeft?: () => React.ReactNode
  renderRight?: () => React.ReactNode
  children?: React.ReactNode
  style?: StyleProp<ViewStyle>
  onLayout?: (event: LayoutChangeEvent) => void
}): React.ReactNode
export function HeaderText(props: {
  children?: React.ReactNode
  style?: StyleProp<TextStyle>
}): React.ReactNode
