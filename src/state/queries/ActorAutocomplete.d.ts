import {type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export function RQKEY(prefix: string): string[]
export function useActorAutocompleteQuery(
  prefix: string,
  maintainData?: boolean,
  limit?: number,
): UseQueryResult<app.bsky.actor.defs.ProfileViewBasic[], Error>
export type ActorAutocompleteFn = (input: {
  query: string
  limit?: number
}) => Promise<app.bsky.actor.defs.ProfileViewBasic[]>
export function useActorAutocompleteFn(): ActorAutocompleteFn
