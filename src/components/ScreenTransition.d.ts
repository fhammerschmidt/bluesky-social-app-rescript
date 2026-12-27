import {type ComponentType, type ReactNode} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
type ScreenTransitionProps = {
  direction: 'Backward' | 'Forward'
  style?: StyleProp<ViewStyle>
  children: ReactNode
  enabledWeb?: boolean
}
export const ScreenTransition: ComponentType<ScreenTransitionProps>
export const make: ComponentType<ScreenTransitionProps>
