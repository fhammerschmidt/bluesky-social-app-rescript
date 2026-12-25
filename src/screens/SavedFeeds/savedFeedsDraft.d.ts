import {type UsePreferencesQueryResponse} from '#/state/queries/preferences/types'
import {type app} from '#/lexicons'
export function isInvalidSavedFeed(feed: app.bsky.actor.defs.SavedFeed): boolean
export function useSavedFeedsDraft(preferences: UsePreferencesQueryResponse): {
  currentFeeds: app.bsky.actor.defs.SavedFeed[]
  setCurrentFeeds: React.Dispatch<
    React.SetStateAction<app.bsky.actor.defs.SavedFeed[]>
  >
  invalidCount: number
  removedInvalidCount: number
}
