import {type FeedDescriptor} from '#/state/queries/LegacyPostFeedQuery'
import {type ListRef} from '#/view/com/util/List'

interface SectionRef {
  scrollToTop: () => void
}

interface FeedSectionProps {
  ref?: React.Ref<SectionRef>
  feed: FeedDescriptor
  headerHeight: number
  scrollElRef: ListRef
  isFocused: boolean
  isOwner: boolean
  onPressAddUser: () => void
}

export declare function FeedSection(props: FeedSectionProps): React.JSX.Element
export {FeedSection as make}
