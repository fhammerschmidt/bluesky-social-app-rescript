import {type ReactNode} from 'react'
import {
  type AnimatedRef,
  type default as Animated,
  type SharedValue,
} from 'react-native-reanimated'
interface SortableListProps<T> {
  data: T[]
  keyExtractor: (item: T) => string
  renderItem: (item: T, dragHandle: ReactNode) => ReactNode
  onReorder: (data: T[]) => void
  onDragStart?: () => void
  onDragEnd?: () => void
  itemHeight: number
  scrollRef?: AnimatedRef<Animated.ScrollView>
  scrollOffset?: SharedValue<number>
}
export function SortableList<T>(props: SortableListProps<T>): ReactNode
