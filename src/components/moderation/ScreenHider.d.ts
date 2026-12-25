import {type ComponentType, type PropsWithChildren} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
import {type ModerationUI} from '@bsky/sdk/moderation'
export const ScreenHider: ComponentType<
  PropsWithChildren<{
    testID?: string
    screenDescription: string
    modui: ModerationUI
    style?: StyleProp<ViewStyle>
    containerStyle?: StyleProp<ViewStyle>
  }>
>
export const make: typeof ScreenHider
