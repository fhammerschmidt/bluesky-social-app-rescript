import type {StyleProp, ViewStyle} from 'react-native'
import type {ComponentType, ReactNode} from 'react'
export const FormContainer: ComponentType<{
  testID?: string
  titleText?: ReactNode
  children: ReactNode
  style?: StyleProp<ViewStyle>
}>
export const make: typeof FormContainer
