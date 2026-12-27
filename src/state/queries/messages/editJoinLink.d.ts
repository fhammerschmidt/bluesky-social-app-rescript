import {type UseMutationResult} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoCacheSnapshot} from './utils/convoCache'

export function useEditJoinLink(
  convoId: string | undefined,
  options: {
    onSuccess?: (data: chat.bsky.group.editJoinLink.$OutputBody) => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  chat.bsky.group.editJoinLink.$OutputBody,
  Error,
  {joinRule: chat.bsky.group.defs.JoinRule; requireApproval: boolean},
  ConvoCacheSnapshot | undefined
>
