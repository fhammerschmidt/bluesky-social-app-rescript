import {type app} from '#/lexicons'
export type EditPostState =
  | {status: 'unavailable'}
  | {status: 'accountTooNew'; daysLeft: number}
  | {status: 'available'; timeRemaining: number}
export function useEditPostState(
  post: app.bsky.feed.defs.PostView,
): EditPostState
