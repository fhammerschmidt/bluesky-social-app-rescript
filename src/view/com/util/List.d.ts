import {type FlatListPropsWithLayout} from 'react-native-reanimated'

import {type FlatList_INTERNAL} from './Views'

export type ListMethods = FlatList_INTERNAL
// This is a generic type; we could update ~30 call sites but this approach is consistent with RN internals. -dsb
// eslint-disable-next-line @typescript-eslint/no-explicit-any
export type ListProps<ItemT = any> = Omit<
  FlatListPropsWithLayout<ItemT>,
  | 'onMomentumScrollBegin' // Use ScrollContext instead.
  | 'onMomentumScrollEnd' // Use ScrollContext instead.
  | 'onScroll' // Use ScrollContext instead.
  | 'onScrollBeginDrag' // Use ScrollContext instead.
  | 'onScrollEndDrag' // Use ScrollContext instead.
  | 'refreshControl' // Pass refreshing and/or onRefresh instead.
  | 'contentOffset' // Pass headerOffset instead.
  | 'progressViewOffset' // Can't be an animated value
> & {
  onScrolledDownChange?: (isScrolledDown: boolean) => void
  headerOffset?: number
  refreshing?: boolean
  onRefresh?: () => void
  /** The index may be unavailable for native viewability tokens. */
  onItemSeen?: (item: ItemT, index: number | undefined) => void
  desktopFixedHeight?: number | boolean
  // Web only prop to contain the scroll to the container rather than the window
  disableFullWindowScroll?: boolean
  /** Disable the centered native tablet column for full-bleed content. */
  disableTabletLayout?: boolean
  sideBorders?: boolean
  progressViewOffset?: number
}
export type ListRef = React.RefObject<FlatList_INTERNAL | null>

export const List: React.ForwardRefExoticComponent<
  React.PropsWithoutRef<ListProps> & React.RefAttributes<ListMethods>
>
