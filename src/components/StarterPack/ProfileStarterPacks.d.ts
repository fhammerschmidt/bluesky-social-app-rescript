import {type JSX} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type EmptyStateButtonProps} from '#/view/com/util/EmptyState'
import {type ListRef} from '#/view/com/util/List'
interface SectionRef {
  scrollToTop: () => void
}
interface ProfileFeedgensProps {
  ref?: React.Ref<SectionRef>
  scrollElRef: ListRef
  did: string
  headerOffset: number
  enabled?: boolean
  style?: StyleProp<ViewStyle>
  testID?: string
  setScrollViewTag: (tag: number | null) => void
  isMe: boolean
  emptyStateMessage?: string
  emptyStateButton?: EmptyStateButtonProps
  emptyStateIcon?: React.ComponentType | React.ReactElement
}
export function ProfileStarterPacks(props: ProfileFeedgensProps): JSX.Element
