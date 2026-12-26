import {
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type app, type chat} from '#/lexicons'

// App notification preferences live on the appview. Chat preferences live on a
// separate chat service proxy that can be up or down independently, so they are
// fetched and cached separately. This combined type names every preference for
// the generic settings dialog, but it is never the shape of a query response.
export type NotificationSettingsPreferences = Omit<
  app.bsky.notification.defs.Preferences,
  'chat'
> &
  Partial<Pick<chat.bsky.notification.defs.Preferences, 'chat' | 'chatRequest'>>

export type AppNotificationSettingsPreferences = Omit<
  app.bsky.notification.defs.Preferences,
  'chat'
>

export type ChatNotificationSettingsPreferences = Pick<
  chat.bsky.notification.defs.Preferences,
  'chat' | 'chatRequest'
>

export type NotificationSettingsPreferenceName = Exclude<
  keyof NotificationSettingsPreferences,
  '$type'
>

export type NotificationSettingsPreference =
  | app.bsky.notification.defs.Preference
  | app.bsky.notification.defs.FilterablePreference
  | chat.bsky.notification.defs.ChatPreference

export function isChatPreferenceName(
  name: NotificationSettingsPreferenceName,
): name is 'chat' | 'chatRequest'
export function useNotificationSettingsQuery(options?: {
  enabled?: boolean
}): UseQueryResult<AppNotificationSettingsPreferences>
export function useChatNotificationSettingsQuery(options?: {
  enabled?: boolean
}): UseQueryResult<ChatNotificationSettingsPreferences>
export function useNotificationSettingsUpdateMutation(): UseMutationResult<
  void,
  Error,
  Partial<NotificationSettingsPreferences>
>
