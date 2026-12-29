import {type Pressable, type StyleProp, type ViewStyle} from 'react-native'
interface PressableWithHoverProps extends React.ComponentPropsWithRef<Pressable> {
  hoverStyle: StyleProp<ViewStyle>
}

export function PressableWithHover(
  props: PressableWithHoverProps,
): React.ReactElement
export const make: typeof PressableWithHover
