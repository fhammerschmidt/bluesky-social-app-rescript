import {type FeedSourceFeedInfo} from '#/state/queries/feedQueries'
export function DialogInner(props: {
  info: FeedSourceFeedInfo
  likeUri: string
  setLikeUri: (uri: string) => void
  likeCount: number
  isPinned: boolean
  isTrending: boolean
  onTogglePinned: () => void
  isFeedStateChangePending: boolean
  onOpenShareSheet?: () => void
}): React.ReactNode
