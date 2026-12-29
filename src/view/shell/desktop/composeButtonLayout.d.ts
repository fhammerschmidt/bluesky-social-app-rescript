import {type StyleProp, type ViewStyle} from 'react-native'

export function getComposeButtonLayout(props: {
  minimal: boolean
  isNative: boolean
}): {
  container: StyleProp<ViewStyle>
  button: StyleProp<ViewStyle>
}
