import {
  type ComponentRef,
  type ForwardRefExoticComponent,
  type MemoExoticComponent,
  type PropsWithChildren,
  type PropsWithoutRef,
  type RefAttributes,
} from 'react'
import {type View, type ViewProps} from 'react-native'
import type Animated from 'react-native-reanimated'

/** Avoid using FlatList_INTERNAL; use List where possible. */
export const FlatList_INTERNAL: MemoExoticComponent<typeof Animated.FlatList>
export type FlatList_INTERNAL = ComponentRef<typeof Animated.FlatList>
/** @deprecated use Layout components */
export const ScrollView: typeof Animated.ScrollView
export type ScrollView = ComponentRef<typeof Animated.ScrollView>
/** @deprecated use Layout components */
export const CenteredView: ForwardRefExoticComponent<
  PropsWithoutRef<
    PropsWithChildren<ViewProps & {sideBorders?: boolean; topBorder?: boolean}>
  > &
    RefAttributes<ComponentRef<typeof View>>
>
