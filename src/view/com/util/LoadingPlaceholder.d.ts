import {type DimensionValue, type StyleProp, type ViewStyle} from 'react-native'

export function LoadingPlaceholder(props: {
  width: DimensionValue
  height: DimensionValue | undefined
  style?: StyleProp<ViewStyle>
}): React.ReactElement
export function NotificationLoadingPlaceholder(props: {
  style?: StyleProp<ViewStyle>
}): React.ReactElement
export function ProfileCardLoadingPlaceholder(props: {
  style?: StyleProp<ViewStyle>
}): React.ReactElement
export function NotificationFeedLoadingPlaceholder(): React.ReactElement
export function ProfileCardFeedLoadingPlaceholder(): React.ReactElement
