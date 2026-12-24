import {type StyleProp, type ViewStyle} from 'react-native'

import {type ListRef} from '#/view/com/util/List'

interface SectionRef {
  scrollToTop: () => void
}

interface ProfileListsProps {
  ref?: React.Ref<SectionRef>
  did: string
  scrollElRef: ListRef
  headerOffset: number
  enabled?: boolean
  style?: StyleProp<ViewStyle>
  testID?: string
  setScrollViewTag: (tag: number | null) => void
}

export declare function ProfileLists(
  props: ProfileListsProps,
): React.ReactElement
