import {type ReactElement, type ReactNode} from 'react'
import {type AnimatedRef} from 'react-native-reanimated'
export function GrowableBanner(props: {
  backButton?: ReactNode
  children: ReactNode
  onPress?: () => void
  bannerRef?: AnimatedRef
  testID?: string
  label?: string
}): ReactElement
