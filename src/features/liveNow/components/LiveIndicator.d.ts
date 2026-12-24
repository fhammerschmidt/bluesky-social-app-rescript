import {type ReactElement} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

export function LiveIndicator(props: {
  size?: 'tiny' | 'small' | 'large'
  style?: StyleProp<ViewStyle>
}): ReactElement
