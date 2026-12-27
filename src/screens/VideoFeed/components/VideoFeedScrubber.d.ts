import type {NativeGesture} from 'react-native-gesture-handler'
import type {SharedValue} from 'react-native-reanimated'
import type {VideoPlayer} from 'expo-video'
import type {ReactNode} from 'react'

export const VIDEO_PLAYER_BOTTOM_INSET: number
export function Scrubber(props: {
  active: boolean
  player?: VideoPlayer
  seekingAnimationSV: SharedValue<number>
  scrollGesture: NativeGesture
  children?: ReactNode
}): ReactNode
