import {type UseMutationResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
type MutationArgs =
  | {action: 'create'; post: app.bsky.feed.defs.PostView}
  | {action: 'delete'; uri: string}
export declare function useBookmarkMutation(): UseMutationResult<
  void,
  Error,
  MutationArgs,
  unknown
>
