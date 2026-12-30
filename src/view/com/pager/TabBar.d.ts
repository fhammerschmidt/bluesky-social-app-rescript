import type {SharedValue} from 'react-native-reanimated'
import type {ReactNode} from 'react'

export interface TabBarProps {
  testID?: string
  selectedPage: number
  items: string[]
  unread?: boolean[]
  align?: 'center' | 'left'
  indicatorColor?: string
  backgroundColor?: string
  onSelect?: (index: number) => void
  onPressSelected?: (index: number) => void
  dragProgress?: SharedValue<number>
  dragState?: SharedValue<'idle' | 'dragging' | 'settling'>
  transparent?: boolean
}

export function TabBar(props: TabBarProps): ReactNode
