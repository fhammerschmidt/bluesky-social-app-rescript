import {type UseMutationResult} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoCacheSnapshot} from './utils/convoCache'

export function useDisableJoinLink(
  convoId: string | undefined,
  options: {
    onSuccess?: (data: chat.bsky.group.disableJoinLink.$OutputBody) => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  chat.bsky.group.disableJoinLink.$OutputBody,
  Error,
  void,
  ConvoCacheSnapshot | undefined
>
