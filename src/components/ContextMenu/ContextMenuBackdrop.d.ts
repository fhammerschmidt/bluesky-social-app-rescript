import {type SharedValue} from 'react-native-reanimated'

export function Backdrop(props: {
  animation: SharedValue<number>
  intensity?: number
  onPress?: () => void
}): React.ReactNode
