import {
  type ComponentRef,
  type ForwardRefExoticComponent,
  type PropsWithChildren,
  type PropsWithoutRef,
  type RefAttributes,
} from 'react'
import {
  type FlatListProps,
  type ScrollViewProps,
  type View,
  type ViewProps,
} from 'react-native'
import type Animated from 'react-native-reanimated'

/** @deprecated use Layout components */
export const CenteredView: ForwardRefExoticComponent<
  PropsWithoutRef<
    PropsWithChildren<ViewProps & {sideBorders?: boolean; topBorder?: boolean}>
  > &
    RefAttributes<ComponentRef<typeof View>>
>
export const FlatList_INTERNAL: ForwardRefExoticComponent<
  PropsWithoutRef<
    PropsWithChildren<
      Omit<FlatListProps<unknown>, 'CellRendererComponent'> & {
        desktopFixedHeight?: boolean | number
      }
    >
  > &
    RefAttributes<ComponentRef<typeof Animated.FlatList>>
>
/** @deprecated use Layout components */
export const ScrollView: ForwardRefExoticComponent<
  PropsWithoutRef<PropsWithChildren<ScrollViewProps>> &
    RefAttributes<ComponentRef<typeof Animated.ScrollView>>
>
