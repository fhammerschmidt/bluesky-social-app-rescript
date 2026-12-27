import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseInfiniteQueryResult,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
type JoinRequestAction = 'approve' | 'reject'
type JoinRequestOutput<A extends JoinRequestAction> = A extends 'approve'
  ? chat.bsky.group.approveJoinRequest.$OutputBody
  : chat.bsky.group.rejectJoinRequest.$OutputBody
type Snapshot = {
  prevRequests:
    InfiniteData<chat.bsky.group.listJoinRequests.$OutputBody> | undefined
  prevMembers: chat.bsky.actor.defs.ProfileViewBasic[] | undefined
}
export function useJoinRequestMutation<A extends JoinRequestAction>(
  action: A,
  convoId: string | undefined,
  options: {
    onSuccess?: (data: JoinRequestOutput<A>) => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  JoinRequestOutput<A>,
  Error,
  {member: string},
  Snapshot | undefined
>
