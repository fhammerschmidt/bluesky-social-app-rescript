import {type ThreadItem} from '#/state/queries/usePostThread/types'
import {type OnPostSuccessData} from '#/state/shell/ShellComposerState'
import {type app} from '#/lexicons'

export function ThreadItemAnchor(props: {
  item: Extract<ThreadItem, {type: 'threadPost'}>
  showViewCount?: boolean
  onPostSuccess?: (data: OnPostSuccessData) => void
  threadgateRecord?: app.bsky.feed.threadgate.Main
}): React.JSX.Element
export const make: typeof ThreadItemAnchor
export function ThreadItemAnchorSkeleton(): React.JSX.Element
