import {
  type AnimatedRef,
  type MeasuredDimensions,
} from 'react-native-reanimated'

export function measureThumb(
  thumbRef: AnimatedRef | null | undefined,
): MeasuredDimensions | null
