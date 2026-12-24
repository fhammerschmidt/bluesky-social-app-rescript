import {type $Typed} from '@atproto/lex'
import {type toDatetimeString} from '@atproto/syntax'
import {type UseMutationResult} from '@tanstack/react-query'

import {type LinkMeta} from '#/lib/link-meta/linkMeta'
import {type app} from '#/lexicons'

type LiveRecord = {
  $type: 'app.bsky.actor.status'
  createdAt: ReturnType<typeof toDatetimeString>
  status: 'app.bsky.actor.status#live'
  durationMinutes: number
  embed: $Typed<app.bsky.embed.external.Main> | undefined
}
export function useUpsertLiveStatusMutation(
  duration: number,
  linkMeta: LinkMeta | null | undefined,
  createdAt?: string,
): UseMutationResult<
  {record: LiveRecord; image: string | undefined},
  unknown,
  void,
  unknown
>
