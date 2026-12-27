import {type UseMutationResult} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
export function useGetConvoForMembers(options: {
  onSuccess?: (data: chat.bsky.convo.getConvoForMembers.$OutputBody) => void
  onError?: (error: Error) => void
}): UseMutationResult<
  chat.bsky.convo.getConvoForMembers.$OutputBody,
  Error,
  string[]
>
