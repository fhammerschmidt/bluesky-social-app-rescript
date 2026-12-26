import {type Client} from '@atproto/lex'
import {type UseMutationResult} from '@tanstack/react-query'

import {type chat, type com} from '#/lexicons'

type Update = {
  allowIncoming?: 'all' | 'none' | 'following'
  allowGroupInvites?: 'all' | 'none' | 'following'
}
export function useUpdateActorDeclaration(options: {
  onSuccess?: () => void
  onError?: (error: Error) => void
}): UseMutationResult<com.atproto.repo.putRecord.$OutputBody, Error, Update>
export function useDeleteActorDeclaration(): UseMutationResult<
  com.atproto.repo.deleteRecord.$OutputBody,
  Error,
  void
>
export function fetchActorDeclarationRecord(input: {
  client: Client
  did?: string
}): Promise<chat.bsky.actor.declaration.Main | undefined>
