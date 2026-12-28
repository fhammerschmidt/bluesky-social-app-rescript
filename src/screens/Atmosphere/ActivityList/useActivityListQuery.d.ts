import {type Client} from '@atproto/lex'
import {type AtUriString} from '@atproto/syntax'
import {type ModerationUI} from '@bsky/sdk/moderation'
import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type AtmosphereContent} from '#/components/atmosphere/atmosphereContent'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
type ActivityListPage = {
  items: {
    uri: AtUriString
    view: app.bsky.unspecced.getAtmosphereRecordViews.RecordView['view']
  }[]
  /** Offset into `uris` of the next page. */
  cursor: number | undefined
}

export function fetchActivityListPage(
  client: Client,
  uris: AtUriString[],
  start: number,
): Promise<ActivityListPage>
export type ActivityListItem =
  | {uri: AtUriString; content: AtmosphereContent; moderation: ModerationUI}
  | {uri: AtUriString; content: undefined}

export function useActivityListQuery(
  uris: AtUriString[],
): UseInfiniteQueryResult<InfiniteData<ActivityListItem[], number>>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<bsky.profile.AnyProfileView, void>
