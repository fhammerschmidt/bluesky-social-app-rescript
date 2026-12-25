module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
type session = {accounts: array<BadgeUi.account>, currentAccount: Nullable.t<BadgeUi.account>}
@module("#/state/session") external useSession: unit => session = "useSession"
@get external handle: BadgeUi.account => string = "handle"
type sessionApi = {logoutEveryAccount: [#Settings] => unit, removeAccount: BadgeUi.account => unit}
@module("#/state/session") external useSessionApi: unit => sessionApi = "useSessionApi"

type switcher = {
  pendingDid: Nullable.t<string>,
  onPressSwitchAccount: (BadgeUi.account, [#Settings]) => promise<unit>,
}

@module("#/lib/hooks/useAccountSwitcher")
external useAccountSwitcher: unit => switcher = "useAccountSwitcher"

type profileQuery = {data: Nullable.t<Profile.view>}
type profileProps = {did: option<string>}

@module("#/state/queries/profile")
external useProfileQuery: profileProps => profileQuery = "useProfileQuery"

type profiles = {profiles: Nullable.t<array<Profile.view>>}
type profilesQuery = {data: Nullable.t<profiles>}
type profilesProps = {handles: array<string>}

@module("#/state/queries/profile")
external useProfilesQuery: profilesProps => profilesQuery = "useProfilesQuery"

@module("#/components/contacts/countryAllowlist")
external useContactsEnabled: unit => bool = "useIsFindContactsFeatureEnabledBasedOnGeolocation"

type features
@get external features: PostUi.analytics => features = "features"
@get external disableContacts: features => unknown = "ImportContactsSettingsDisable"
@send external enabledFeature: (features, unknown) => bool = "enabled"
@module("#/env") external isInternal: bool = "IS_INTERNAL"
@module("#/env") external isIOS: bool = "IS_IOS"
@module("#/lib/constants") external helpDeskUrl: string = "HELP_DESK_URL"
type loggedOutControls = {setShowLoggedOut: bool => unit}

@module("#/state/shell/logged-out")
external useLoggedOutViewControls: unit => loggedOutControls = "useLoggedOutViewControls"

@module("#/state/util")
external useCloseAllActiveElements: unit => unit => unit = "useCloseAllActiveElements"

@module("#/state/persisted") external clearStorage: unit => promise<unit> = "clearStorage"
@module("#/state/persisted") external getReminders: [#reminders] => dict<unknown> = "get"

@module("#/state/persisted")
external writeReminders: ([#reminders], dict<unknown>) => promise<unknown> = "write"

type startAction = {@as("type") kind: [#start]}

@module("#/state/shell")
external useOnboardingDispatch: unit => startAction => unit = "useOnboardingDispatch"

type chatDelete = {mutate: unit => unit}

@module("#/state/queries/messages/actor-declaration")
external useDeleteActorDeclaration: unit => chatDelete = "useDeleteActorDeclaration"

type ota = {
  tryApplyUpdate: string => promise<unknown>,
  restoreDefaultChannel: unit => promise<unknown>,
  isCurrentlyRunningPullRequestDeployment: option<bool>,
  currentChannel: option<string>,
}

@module("#/lib/hooks/useOTAUpdates")
external useApplyPullRequestOTAUpdate: unit => ota = "useApplyPullRequestOTAUpdate"

@module("#/storage/hooks/activity-subscriptions-nudged")
external useActivitySubscriptionsNudged: unit => (bool, bool => unit) =
  "useActivitySubscriptionsNudged"

@send external deviceSet: (InviteFriendsUi.storage, array<string>, bool) => unit = "set"

@module("#/components/PolicyUpdateOverlay/updates/202508/config")
external policyUpdateId: string = "ID"

type infoToast = {@as("type") kind: [#info]}
@module("#/components/Toast") external showInfo: (string, infoToast) => unit = "show"
@module("#/alf") @scope(("tokens", "space")) external spaceLg: float = "lg"
@module("#/alf") @scope("atoms") external ptXs: Style.t = "pt_xs"
@module("#/alf") @scope("atoms") external pbXl: Style.t = "pb_xl"
@module("#/alf") @scope("atoms") external pr2xl: Style.t = "pr_2xl"
@module("#/alf") @scope("atoms") external pXl: Style.t = "p_xl"
@module("#/alf") @scope("atoms") external text4xl: Style.t = "text_4xl"
@module("#/alf") @scope("atoms") external text3xl: Style.t = "text_3xl"

module AgeNotice = {
  type props = {style: Style.t}

  @module("#/components/ageAssurance/AgeAssuranceDismissibleNotice")
  external make: React.component<props> = "AgeAssuranceDismissibleNotice"
}

module AvatarStack = {
  type props = {profiles: array<string>}
  @module("#/components/AvatarStack") external make: React.component<props> = "AvatarStackWithFetch"
}

module Avatar = {
  type props = {
    size: float,
    avatar: Nullable.t<string>,
    moderation: Profile.ui,
    @as("type") kind: [#labeler | #user],
    live: bool,
    hideLiveBadge?: bool,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module SwitchAccountDialog = {
  type props = {control: BadgeUi.dialogControl}

  @module("#/components/dialogs/SwitchAccount")
  external make: React.component<props> = "SwitchAccountDialog"
}

module PromptBasic = {
  type props = {
    control: BadgeUi.dialogControl,
    title: string,
    description: string,
    onConfirm: unit => unit,
    confirmButtonCta: string,
    cancelButtonCta?: string,
    confirmButtonColor: [#negative],
  }

  @module("#/components/Prompt") external make: React.component<props> = "Basic"
}

module MenuRoot = {
  type props = {children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Root"
}

module MenuOuter = {
  type props = {children: React.element, showCancel: bool}
  @module("#/components/Menu") external make: React.component<props> = "Outer"
}

module Dots = {
  type props = {size: [#md], style: Style.t}

  @module("#/components/icons/SvgIconDotGrid")
  external make: React.component<props> = "DotGrid3x1_Stroke2_Corner0_Rounded"
}

module Button = {
  type props = {
    onPress: unit => unit,
    label: string,
    color: [#primary | #secondary],
    size: [#small],
    style?: Style.t,
    disabled?: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module GrowthbookDialog = {
  type props = {control: BadgeUi.dialogControl}

  @module("#/screens/Settings/components/GrowthbookDialog")
  external make: React.component<props> = "GrowthbookDialog"
}

@get @return(nullable)
external unreadTotal: ModerationInboxQueries.unreadCounts => option<float> = "total"
