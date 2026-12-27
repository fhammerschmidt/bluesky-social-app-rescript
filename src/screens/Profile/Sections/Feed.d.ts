import {type FeedDescriptor} from '#/state/queries/LegacyPostFeedQuery'
import {type PostFeedRef} from '#/view/com/posts/LegacyPostFeed'
import {
  type EmptyState,
  type EmptyStateButtonProps,
} from '#/view/com/util/EmptyState'
import {type ListRef} from '#/view/com/util/List'
import {type SectionRef} from './types'
interface FeedSectionProps {
  ref?: React.Ref<SectionRef>
  feed: FeedDescriptor
  headerHeight: number
  isFocused: boolean
  scrollElRef: ListRef
  ignoreFilterFor?: string
  setScrollViewTag: (tag: number | null) => void
  emptyStateMessage?: string
  emptyStateButton?: EmptyStateButtonProps
  emptyStateIcon?: NonNullable<React.ComponentProps<typeof EmptyState>['icon']>
  postFeedRef?: React.Ref<PostFeedRef>
}

export function ProfileFeedSection(props: FeedSectionProps): React.ReactElement
