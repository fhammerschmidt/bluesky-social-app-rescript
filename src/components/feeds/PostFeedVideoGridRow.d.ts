import {type FeedPostSliceItem} from '#/state/queries/LegacyPostFeedQuery'
import {type VideoFeedSourceContext} from '#/screens/VideoFeed/types'
export function useVideoGridColumns(): number
export function PostFeedVideoGridRow(props: {
  items: FeedPostSliceItem[]
  sourceContext: VideoFeedSourceContext
}): React.ReactElement | null
export function PostFeedVideoGridRowPlaceholder(): React.ReactElement
