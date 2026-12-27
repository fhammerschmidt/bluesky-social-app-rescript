import {type UseMutationResult} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoCacheSnapshot} from './utils/convoCache'

export function useEnableJoinLink(
  convoId: string | undefined,
  options: {
    onSuccess?: (data: chat.bsky.group.enableJoinLink.$OutputBody) => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  chat.bsky.group.enableJoinLink.$OutputBody,
  Error,
  void,
  ConvoCacheSnapshot | undefined
>
