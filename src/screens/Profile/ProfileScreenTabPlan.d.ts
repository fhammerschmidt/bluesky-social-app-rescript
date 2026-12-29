export type Tab =
  | 'Labels'
  | 'Lists'
  | 'Posts'
  | 'Replies'
  | 'Media'
  | 'Videos'
  | 'Likes'
  | 'Feeds'
  | 'StarterPacks'
export function visible(visibility: {
  hasLabeler: boolean
  showReplies: boolean
  isMe: boolean
  showFeeds: boolean
  showStarterPacks: boolean
  showLists: boolean
}): Tab[]
export function initialPage(tabs: Tab[], routeTab?: string): number
