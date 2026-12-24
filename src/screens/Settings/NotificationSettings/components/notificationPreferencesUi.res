module Style = Bindings.NativeStyle

type name = [
  | #like
  | #quote
  | #reply
  | #follow
  | #repost
  | #mention
  | #verified
  | #unverified
  | #likeViaRepost
  | #subscribedPost
  | #repostViaRepost
  | #starterpackJoined
  | #chat
  | #chatRequest
]

// Open SDK preference records: preserve unknown own enumerable keys during spread.
type preference = dict<unknown>
@get external push: preference => bool = "push"
@get external list: preference => bool = "list"
@get external includeValue: preference => option<string> = "include"
type mutation = {mutate: dict<preference> => unit}

@module("#/state/queries/notifications/settings")
external useNotificationSettingsUpdateMutation: unit => mutation =
  "useNotificationSettingsUpdateMutation"

module FilterItem = {
  type state = {selected: bool}
  type props = {highlightRow: bool, label: string, name: string, children: state => React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module Dialog = {
  type props = {
    control: BadgeUi.dialogControl,
    name: name,
    icon: TEMPLATE.icon,
    titleText: React.element,
    subtitleText: React.element,
    allowDisableInApp?: bool,
    syncOthers?: array<name>,
  }

  @module("#/components/dialogs/NotificationSettingsDialog")
  external make: React.component<props> = "NotificationSettingsDialog"
}
