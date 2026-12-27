import {type UseMutationResult} from '@tanstack/react-query'

import {type chat} from '#/lexicons'

export function useRequestJoinGroupChat(options?: {
  onSuccess?: (data: chat.bsky.group.requestJoin.$OutputBody) => void
  onError?: (error: Error) => void
}): UseMutationResult<
  chat.bsky.group.requestJoin.$OutputBody,
  Error,
  {code: string},
  unknown
>
