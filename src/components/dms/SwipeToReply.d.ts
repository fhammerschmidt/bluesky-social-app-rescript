import {type PanGesture} from 'react-native-gesture-handler'
export function SwipeToReply(props: {
  isFromSelf: boolean
  onReply: () => void
  enabled?: boolean
  children: (swipeGesture: PanGesture) => React.ReactNode
}): React.ReactNode
