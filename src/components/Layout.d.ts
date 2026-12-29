import {type ComponentProps} from 'react'
import {type NamedExoticComponent} from 'react'
import {
  type StyleProp,
  type View,
  type ViewProps,
  type ViewStyle,
} from 'react-native'
import type Animated from 'react-native-reanimated'
import {
  type AnimatedRef,
  type AnimatedScrollViewProps,
} from 'react-native-reanimated'

export * from '#/components/Layout/layoutConstants'
export * as Header from '#/components/Layout/layoutHeader'
export type ScreenProps = ComponentProps<typeof View> & {
  style?: StyleProp<ViewStyle>
  noInsetTop?: boolean
  minimalShell?: boolean
  fullBleed?: boolean
}
export const Screen: NamedExoticComponent<ScreenProps>
export type ContentProps = AnimatedScrollViewProps & {
  style?: StyleProp<ViewStyle>
  contentContainerStyle?: StyleProp<ViewStyle>
  ignoreTabletLayoutOffset?: boolean
  ref?: AnimatedRef<Animated.ScrollView>
}
export const Content: NamedExoticComponent<ContentProps>
export const Center: NamedExoticComponent<
  ViewProps & {ignoreTabletLayoutOffset?: boolean}
>
