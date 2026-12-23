import type * as bsky from '#/types/bsky'

export function PostRepliedTo(props: {
  parentAuthor: string | bsky.profile.AnyProfileView | undefined
  isParentBlocked?: boolean
  isParentNotFound?: boolean
}): React.ReactElement | null
