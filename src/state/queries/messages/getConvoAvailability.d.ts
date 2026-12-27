import {type UseQueryResult} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
export function RQKEY(did: string): string[]
export function useGetConvoAvailabilityQuery(
  did: string,
  options?: {enabled?: boolean},
): UseQueryResult<chat.bsky.convo.getConvoAvailability.$OutputBody, Error>
