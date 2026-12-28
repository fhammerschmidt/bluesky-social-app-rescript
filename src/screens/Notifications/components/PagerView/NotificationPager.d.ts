import {type ReactNode} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
import {type SharedValue} from 'react-native-reanimated'
export type PagerScrollState = 'idle' | 'dragging' | 'settling'
export type PagerRenderProps = {
  selectedPage: number
  selectPage: (page: number) => void
  dragProgress: SharedValue<number>
  dragState: SharedValue<PagerScrollState>
}
export function Root(props: {
  children: ReactNode
  initialPage?: number
  onPageSelected?: (page: number) => void
  onTabPressed?: (page: number) => void
  onPageScrollStateChanged?: (state: PagerScrollState) => void
  style?: StyleProp<ViewStyle>
  testID?: string
}): ReactNode
export function Content(props: {
  children: ReactNode
  manageDrawerGesture?: boolean
  scrollEnabled?: boolean
  style?: StyleProp<ViewStyle>
  testID?: string
}): ReactNode
export function TabBar(props: {
  children: (props: PagerRenderProps) => ReactNode
}): ReactNode
export function usePager(): PagerRenderProps
