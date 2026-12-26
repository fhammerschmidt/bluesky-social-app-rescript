import {type l} from '@atproto/lex'
import {type RichText} from '@bsky/sdk/richtext'
import {type UseMutationResult} from '@tanstack/react-query'

import {type SelfLabel} from '#/lib/moderation'
import {type app} from '#/lexicons'
export {EditNotConfirmedError, PostChangedError} from './EditPostErrors'
export type EditPostInput = {
  post: app.bsky.feed.defs.PostView
  richtext: RichText | undefined
  langs: string[]
  alts: string[]
  labels: SelfLabel[]
}
export function useEditPostMutation(): UseMutationResult<
  {cid: l.CidString; record: app.bsky.feed.post.Main},
  Error,
  EditPostInput
>
