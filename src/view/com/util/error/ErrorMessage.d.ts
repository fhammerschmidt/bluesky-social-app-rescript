import {type StyleProp, type ViewStyle} from 'react-native'
export function ErrorMessage(props: {
  message: string
  numberOfLines?: number
  style?: StyleProp<ViewStyle>
  onPressTryAgain?: () => void
}): React.ReactElement
