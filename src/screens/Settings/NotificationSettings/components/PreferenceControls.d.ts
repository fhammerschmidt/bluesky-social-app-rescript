import {
  type NotificationSettingsPreference,
  type NotificationSettingsPreferenceName,
} from '#/state/queries/notifications/settings'
export function PreferenceControls(props: {
  name: NotificationSettingsPreferenceName
  syncOthers?: NotificationSettingsPreferenceName[]
  preference?: NotificationSettingsPreference
  allowDisableInApp?: boolean
}): React.ReactNode
export function Inner(props: {
  name: NotificationSettingsPreferenceName
  syncOthers?: NotificationSettingsPreferenceName[]
  preference: NotificationSettingsPreference
  allowDisableInApp: boolean
}): React.ReactNode
