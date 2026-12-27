import {type UseMutationResult} from '@tanstack/react-query'

import {type chat} from '#/lexicons'

export function useWithdrawJoinGroupChatRequest(options?: {
  onSuccess?: (data: chat.bsky.group.withdrawJoinRequest.$OutputBody) => void
  onError?: (error: Error) => void
}): UseMutationResult<
  chat.bsky.group.withdrawJoinRequest.$OutputBody,
  Error,
  {convoId: string},
  unknown
>
