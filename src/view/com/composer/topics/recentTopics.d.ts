// Temporary TypeScript boundary until the remaining callers move to ReScript.
import {type app} from '#/lexicons'
export function getRecentTopics(did: string): string[]
export function useRecentTopic(
  value: string,
): app.bsky.feed.searchTopics.$OutputBody['topics'][number] | undefined
export function rememberPublishedTopics(did: string, values: string[]): void
