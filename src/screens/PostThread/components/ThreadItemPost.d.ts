import {type ThreadItem} from '#/state/queries/usePostThread/types'
import {type OnPostSuccessData} from '#/state/shell/ShellComposerState'
import {type app} from '#/lexicons'
export type ThreadItemPostProps = {
  item: Extract<ThreadItem, {type: 'threadPost'}>
  overrides?: {moderation?: boolean; topBorder?: boolean}
  onPostSuccess?: (data: OnPostSuccessData) => void
  threadgateRecord?: app.bsky.feed.threadgate.Main
}
export function ThreadItemPost(props: ThreadItemPostProps): React.JSX.Element
export const make: typeof ThreadItemPost
export function ThreadItemPostSkeleton(props: {
  index: number
}): React.JSX.Element
