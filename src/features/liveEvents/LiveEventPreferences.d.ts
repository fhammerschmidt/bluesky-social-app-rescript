import {type updateLiveEventPreferences} from '@bsky/sdk'
import {type UseMutationResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import {type LiveEventFeed, type LiveEventFeedMetricContext} from './types'

export type LiveEventPreferencesAction = Parameters<
  typeof updateLiveEventPreferences
>[1] & {
  __canUndo?: boolean
}
export function useLiveEventPreferences(): Omit<
  ReturnType<typeof import('#/state/queries/preferences').usePreferencesQuery>,
  'data'
> & {
  data: app.bsky.actor.defs.LiveEventPreferences
}
export function useUpdateLiveEventPreferences(props: {
  feed?: LiveEventFeed
  metricContext: LiveEventFeedMetricContext
  onUpdateSuccess?: (props: {
    undoAction: LiveEventPreferencesAction | null
  }) => void
}): UseMutationResult<
  app.bsky.actor.defs.LiveEventPreferences,
  Error,
  LiveEventPreferencesAction,
  {undoAction: LiveEventPreferencesAction | null}
>
