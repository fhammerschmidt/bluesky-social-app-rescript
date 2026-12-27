import {type UseMutationResult} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
export function useCreateGroupChat(options: {
  onSuccess?: (data: chat.bsky.group.createGroup.$OutputBody) => void
  onError?: (error: Error) => void
}): UseMutationResult<
  chat.bsky.group.createGroup.$OutputBody,
  Error,
  {name: string; members: string[]}
>
