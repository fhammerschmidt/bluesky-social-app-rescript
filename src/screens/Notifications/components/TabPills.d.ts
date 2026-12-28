import {type ReactNode} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
import {type SharedValue} from 'react-native-reanimated'
export type TabPillItem = {key: string; label: string}
export function TabPills(props: {
  tabs: TabPillItem[]
  selectedTab: string
  dragProgress: SharedValue<number>
  onSelectTab: (tab: string) => void
  contentContainerStyle?: StyleProp<ViewStyle>
  gutterWidth?: number
  getAccessibilityHint?: (tab: TabPillItem) => string
}): ReactNode
