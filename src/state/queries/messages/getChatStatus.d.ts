import {type UseQueryResult} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
export function useChatActorStatusQuery(): UseQueryResult<
  chat.bsky.actor.getStatus.$OutputBody,
  Error
>
