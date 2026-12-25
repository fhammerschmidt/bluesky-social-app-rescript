import {type app} from '#/lexicons'
type Feed = app.bsky.actor.defs.SavedFeed
type RowProps = {
  feed: Feed
  currentFeeds: Feed[]
  setCurrentFeeds: React.Dispatch<React.SetStateAction<Feed[]>>
}
export function PinnedFeedItem(
  props: RowProps & {
    dragHandle?: React.ReactNode
    index?: number
    total?: number
    onMoveUp?: () => void
    onMoveDown?: () => void
  },
): React.ReactNode
export function UnpinnedFeedItem(props: RowProps): React.ReactNode
export function SectionHeaderText(props: {
  children: React.ReactNode
}): React.ReactNode
export function InvalidFeedsNotice(props: {
  invalidCount: number
  removedCount: number
}): React.ReactNode
