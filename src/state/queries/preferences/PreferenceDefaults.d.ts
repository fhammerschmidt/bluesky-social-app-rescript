import {type DEFAULT_LABEL_SETTINGS} from '@bsky/sdk/moderation'

import {
  type ThreadViewPreferences,
  type UsePreferencesQueryResponse,
} from './types'

export const DEFAULT_LOGGED_OUT_LABEL_PREFERENCES: typeof DEFAULT_LABEL_SETTINGS
export const DEFAULT_HOME_FEED_PREFS: UsePreferencesQueryResponse['feedViewPrefs']
export const DEFAULT_THREAD_VIEW_PREFS: ThreadViewPreferences
export const DEFAULT_LOGGED_OUT_PREFERENCES: UsePreferencesQueryResponse
