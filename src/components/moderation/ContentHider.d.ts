import {type ComponentType, type ReactNode} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
import {type ModerationUI} from '@bsky/sdk/moderation'
export const ContentHider: ComponentType<{
  testID?: string
  modui: ModerationUI | undefined
  ignoreMute?: boolean
  style?: StyleProp<ViewStyle>
  activeStyle?: StyleProp<ViewStyle>
  childContainerStyle?: StyleProp<ViewStyle>
  children?: ReactNode | ((props: {active: boolean}) => ReactNode)
}>
export const make: typeof ContentHider
