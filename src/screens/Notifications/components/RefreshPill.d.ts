import {type SharedValue} from 'react-native-reanimated'
export function RefreshPill(props: {
  visible: boolean
  isScrolledDown: boolean
  headerHeight: number
  titleHeight: SharedValue<number>
  onPress: () => void
}): React.JSX.Element
