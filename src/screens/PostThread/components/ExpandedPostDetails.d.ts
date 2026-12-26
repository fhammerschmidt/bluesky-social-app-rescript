import {type app} from '#/lexicons'

export function ExpandedPostDetails(props: {
  post: app.bsky.feed.defs.PostView
  editedAt: string | undefined
  isThreadAuthor: boolean
  showViewCount: boolean
}): React.JSX.Element
export const make: typeof ExpandedPostDetails
