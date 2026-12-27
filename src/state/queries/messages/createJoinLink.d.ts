import {type UseMutationResult} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoCacheSnapshot} from './utils/convoCache'

export function useCreateJoinLink(
  convoId: string | undefined,
  options: {
    onSuccess?: (data: chat.bsky.group.createJoinLink.$OutputBody) => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  chat.bsky.group.createJoinLink.$OutputBody,
  Error,
  {joinRule: chat.bsky.group.defs.JoinRule; requireApproval: boolean},
  ConvoCacheSnapshot | undefined
>
