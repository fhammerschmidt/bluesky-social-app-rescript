import {type PressableProps, type StyleProp, type ViewStyle} from 'react-native'
type Props = {targetScale?: number; style?: StyleProp<ViewStyle>} & Exclude<
  PressableProps,
  'onPressIn' | 'onPressOut' | 'style'
>
export function PressableScale(props: Props): React.ReactElement
export const make: typeof PressableScale
