import {type AtUriString} from '@atproto/syntax'
import {type UseMutationResult} from '@tanstack/react-query'

import type * as bsky from '#/types/bsky'
export function useListMembershipAddMutation(options?: {
  subject?: bsky.profile.AnyProfileView
  onSuccess?: (data: {uri: AtUriString; cid: string}) => void
  onError?: (error: Error) => void
}): UseMutationResult<
  {uri: AtUriString; cid: string},
  Error,
  {listUri: string; actorDid: string}
>
export function useListMembershipRemoveMutation(options?: {
  onSuccess?: (data: void) => void
  onError?: (error: Error) => void
}): UseMutationResult<
  void,
  Error,
  {listUri: string; actorDid: string; membershipUri: string}
>
