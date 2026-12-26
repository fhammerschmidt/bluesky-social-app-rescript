import {type ReactElement, type ReactNode} from 'react'

import {type app} from '#/lexicons'

export function Provider(props: {children: ReactNode}): ReactElement
export function useThreadgateHiddenReplyUris(): {
  uris: Set<string>
  recentlyUnhiddenUris: Set<string>
}
export function useThreadgateHiddenReplyUrisAPI(): {
  addHiddenReplyUri: (uri: string) => void
  removeHiddenReplyUri: (uri: string) => void
}
export function useMergedThreadgateHiddenReplies(props: {
  threadgateRecord?: app.bsky.feed.threadgate.Main
}): Set<string>
export function useMergeThreadgateHiddenReplies(): (
  threadgate?: app.bsky.feed.threadgate.Main,
) => Set<string>
