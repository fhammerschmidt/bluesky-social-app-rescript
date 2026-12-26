module Style = NativeStyle

type name = NotificationSettingsQuery.name

// Open SDK preference records: preserve unknown own enumerable keys during spread.
type preference = NotificationSettingsQuery.preference
@get external push: preference => bool = "push"
@get external list: preference => bool = "list"
@get external includeValue: preference => option<string> = "include"
type mutation = NotificationSettingsQuery.mutation
let useNotificationSettingsUpdateMutation = NotificationSettingsQuery.useNotificationSettingsUpdateMutation

module FilterItem = {
  type state = {selected: bool}
  type props = {highlightRow: bool, label: string, name: string, children: state => React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

type dialogProps = {
  control: BadgeUi.dialogControl,
  name: name,
  icon: TEMPLATE.icon,
  titleText: React.element,
  subtitleText: React.element,
  allowDisableInApp?: bool,
  syncOthers?: array<name>,
}

type queryOptions = NotificationSettingsQuery.queryOptions
type settingsQuery = NotificationSettingsQuery.settingsQuery
let getPreference = NotificationSettingsQuery.getPreference
let isChatPreferenceName = NotificationSettingsQuery.isChatPreferenceName

let useNotificationSettingsQuery = options =>
  NotificationSettingsQuery.useNotificationSettingsQuery(Some(options))

let useChatNotificationSettingsQuery = options =>
  NotificationSettingsQuery.useChatNotificationSettingsQuery(Some(options))

let useDefaultNotificationSettingsQuery = () =>
  NotificationSettingsQuery.useNotificationSettingsQuery(None)

let useDefaultChatNotificationSettingsQuery = () =>
  NotificationSettingsQuery.useChatNotificationSettingsQuery(None)
