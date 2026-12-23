import {type ComponentType, type ReactElement} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
type TabProps = {
  onSelectTab: (index: number) => void
  interest: string
  active: boolean
  index: number
  interestsDisplayName: string
  onLayout: (index: number, x: number, width: number) => void
}
export function InterestTabs(props: {
  onSelectTab: (tab: string) => void
  interests: string[]
  selectedInterest: string
  interestsDisplayNames: Record<string, string>
  disabled?: boolean
  TabComponent?: ComponentType<TabProps>
  contentContainerStyle?: StyleProp<ViewStyle>
  gutterWidth?: number
}): ReactElement
export function boostInterests(
  boosts?: string[],
): (_a: string, _b: string) => number
