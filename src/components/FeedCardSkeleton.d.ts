import {type ReactNode} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

export function FeedCardListSkeleton(): JSX.Element
export function FeedCardSkeleton(props: {
  index?: number
  style?: StyleProp<ViewStyle>
  showDescription?: boolean
  showTopBorder?: boolean
}): JSX.Element
