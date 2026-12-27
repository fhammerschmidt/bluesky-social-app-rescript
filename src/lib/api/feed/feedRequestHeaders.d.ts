import {type UsePreferencesQueryResponse} from '#/state/queries/preferences'
export function createBskyTopicsHeader(userInterests?: string): {
  'x-atproto-bsky-topics': string
}
export function createBskyFeedHeaders(feedUri: string): Record<string, string>
export function createBskyAppviewHeaders(): Record<string, string>
export function aggregateUserInterests(
  preferences?: UsePreferencesQueryResponse,
): string
export function isBlueskyOwnedFeed(feedUri: string): boolean
