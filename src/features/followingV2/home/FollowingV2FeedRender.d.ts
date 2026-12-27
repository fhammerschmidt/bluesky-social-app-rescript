import {type Context} from '#/view/com/posts/PostFeedRender'
import {type FeedRow} from './FollowingV2PostFeed'
import {type GapFillOutcome} from './queries/postFeed'
export function renderFollowingV2(
  context: Context,
  onFillGap: (cursor: string) => Promise<GapFillOutcome>,
  row: FeedRow,
  rowIndex: number,
): React.ReactNode
