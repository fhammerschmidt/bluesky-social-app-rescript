module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue

type blockInfo = {
  listBlocks: array<BlockedByListDialog.cause>,
  userBlock: option<BlockedByListDialog.cause>,
}

type queryClient
@module("@tanstack/react-query") external useQueryClient: unit => queryClient = "useQueryClient"

@module("#/state/queries/profile")
external cacheProfile: (queryClient, Profile.view) => unit = "unstableCacheProfileView"

@module("#/state/queries/profile")
external useBlockMutationQueue: Profile.view => (
  unit => promise<unknown>,
  unit => promise<unknown>,
) = "useProfileBlockMutationQueue"

type conversation = {id: string, muted: bool}
@get external muted: DmLexicon.convo => bool = "muted"
type queryParams = {convoId: string}
type convoQuery = {data: Nullable.t<conversation>}

@module("#/state/queries/messages/conversation")
external useConvoQuery: queryParams => convoQuery = "useConvoQuery"

type readMutation = {mutate: queryParams => unit}

@module("#/state/queries/messages/conversation")
external useMarkAsRead: unit => readMutation = "useMarkAsReadMutation"

type muteParams = {mute: bool}
type muteResult = {convo: conversation}
type muteOptions = {onSuccess: muteResult => unit, onError: unit => unit}
type muteMutation = {mutate: muteParams => unit}

@module("#/state/queries/messages/mute-conversation")
external useMuteConvo: (string, muteOptions) => muteMutation = "useMuteConvo"

type navigation
type profileParams = {name: string}
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external navigate: (navigation, [#Profile], profileParams) => unit = "navigate"
@get external openControl: BadgeUi.dialogControl => unit => unit = "open"
@module("react-native") @scope("Keyboard") external dismissKeyboard: unit => unit = "dismiss"
type menuControl

module Root = {
  type props = {control: option<menuControl>, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Root"
}

module Trigger = {
  type props = {label: string, children: DmEmojiUi.triggerChild => React.element}
  @module("#/components/Menu") external make: React.component<props> = "Trigger"
}

module Outer = {
  type props = {children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Outer"
}

module Group = {
  type props = {children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Group"
}

module Divider = {
  @module("#/components/Menu") external make: React.component<dict<unknown>> = "Divider"
}

module Item = {
  type props = {label: string, onPress: unit => unit, destructive?: bool, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Item"
}

module ItemIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Menu") external make: React.component<props> = "ItemIcon"
}

module ItemText = {
  type props = {children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "ItemText"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size: [#md]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module ReportDialog = {
  type props = {
    subject: Util.reportSubject,
    control: BadgeUi.dialogControl,
    onAfterSubmit: unit => unit,
  }

  @module("#/components/moderation/ReportDialog")
  external make: React.component<props> = "ReportDialog"
}

@module("#/components/Button") external rawButton: React.component<dict<unknown>> = "Button"
@send external pressTrigger: dict<unknown> => unit = "onPress"
@get external triggerLabel: dict<unknown> => unknown = "accessibilityLabel"
@module("#/alf") @scope("atoms") external transparent: Style.t = "bg_transparent"
