import {
  type LayoutChangeEvent,
  type StyleProp,
  type ViewStyle,
} from 'react-native'
import {type SharedValue} from 'react-native-reanimated'
export function usePagerFade(dragProgress: SharedValue<number>): {
  style: StyleProp<ViewStyle>
  onLayout: ((event: LayoutChangeEvent) => void) | undefined
}
