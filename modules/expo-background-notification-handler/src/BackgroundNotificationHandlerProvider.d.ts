import {type ReactNode} from 'react'

import {type BackgroundNotificationHandlerPreferences} from './ExpoBackgroundNotificationHandler.types'
export function useBackgroundNotificationPreferences(): {
  preferences: BackgroundNotificationHandlerPreferences
  setPref: <Key extends keyof BackgroundNotificationHandlerPreferences>(
    key: Key,
    value: BackgroundNotificationHandlerPreferences[Key],
  ) => void
}
export function BackgroundNotificationPreferencesProvider(props: {
  children: ReactNode
}): ReactNode
