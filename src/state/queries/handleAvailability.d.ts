import {type UseQueryResult} from '@tanstack/react-query'

import {type com} from '#/lexicons'
type Extras = {email?: string; birthDate?: string}
type Options = Extras & {
  username: string
  serviceDomain: string
  serviceDid: string
  enabled: boolean
}
type Result =
  | {available: true}
  | {
      available: false
      suggestions?: com.atproto.temp.checkHandleAvailability.Suggestion[]
    }
export function RQKEY_handleAvailability(
  handle: string,
  domain: string,
  serviceDid: string,
): (string | {handle: string; domain: string; serviceDid: string})[]
export function checkHandleAvailability(
  handle: string,
  serviceDid: string,
  extras: Extras,
): Promise<Result>
export function useHandleAvailabilityQuery(
  options: Options,
  debounceDelayMs?: number,
): {debouncedUsername: string; enabled: boolean; query: UseQueryResult<Result>}
