import {type ComponentType, type PropsWithChildren} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
export const EventStopper: ComponentType<
  PropsWithChildren<{style?: StyleProp<ViewStyle>; onKeyDown?: boolean}>
>
export const make: typeof EventStopper
