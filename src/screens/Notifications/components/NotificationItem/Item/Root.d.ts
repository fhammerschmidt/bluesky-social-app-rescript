import {type ReactNode} from 'react'
import {
  type AccessibilityActionEvent,
  type AccessibilityProps,
  type GestureResponderEvent,
  type StyleProp,
  type ViewStyle,
} from 'react-native'
export const ROW_GUTTER: number
export const ROW_GAP: number
export function useItemContext(): {isRead: boolean}
export function useRowBackgroundColor(isRead: boolean): string
export function useItemBackgroundColor(): string
export function Root(props: {
  href: string
  isRead: boolean
  label?: string
  hint?: string
  accessible?: boolean
  accessibilityRole?: 'link' | 'button'
  expanded?: boolean
  accessibilityActions?: AccessibilityProps['accessibilityActions']
  onAccessibilityAction?: (event: AccessibilityActionEvent) => void
  onBeforePress?: () => void
  onPress?: (event: GestureResponderEvent) => void
  style?: StyleProp<ViewStyle>
  testID?: string
  children: ReactNode
}): ReactNode
export function Content(props: {
  style?: StyleProp<ViewStyle>
  children: ReactNode
}): ReactNode
export function Trailing(props: {
  style?: StyleProp<ViewStyle>
  children: ReactNode
}): ReactNode
