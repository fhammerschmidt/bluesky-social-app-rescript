import {type StyleProp, type ViewStyle} from 'react-native'

import {type NewPostsPillVariant} from './NewPostsPill/presentation'
export type {NewPostsPillVariant}
export type NewPostsPillAuthor = {did: string; avatar?: string}
export function NewPostsPill(props: {
  visible: boolean
  variant?: NewPostsPillVariant
  count?: number
  authors?: NewPostsPillAuthor[]
  showArrow?: boolean
  text?: string
  label?: string
  style?: StyleProp<ViewStyle>
  testID?: string
  onPress: () => void
}): React.JSX.Element | null
