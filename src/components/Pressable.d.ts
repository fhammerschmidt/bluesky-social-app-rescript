import {
  type Pressable as NativePressable,
  type PressableStateCallbackType as NativePressableStateCallbackType,
  type StyleProp,
  type ViewStyle,
} from 'react-native'

export interface PressableStateCallbackType extends NativePressableStateCallbackType {
  /** Provided by react-native-web. */
  readonly focused?: boolean
  /** Provided by react-native-web. */
  readonly hovered?: boolean
}

export type PressableProps = Omit<
  React.ComponentProps<typeof NativePressable>,
  'children' | 'style'
> & {
  children?:
    React.ReactNode | ((state: PressableStateCallbackType) => React.ReactNode)
  style?:
    | StyleProp<ViewStyle>
    | ((state: PressableStateCallbackType) => StyleProp<ViewStyle>)
}

export function Pressable(props: PressableProps): React.ReactNode
