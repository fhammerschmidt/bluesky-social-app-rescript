module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Ui = RescriptUi

type account = {did: string}
type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => Nullable.t<Profile.options> = "useModerationOpts"

@get external handle: Profile.view => string = "handle"
type associated = {labeler: bool}
@get external associated: Profile.view => Nullable.t<associated> = "associated"
type navigation
type routeParams = {name: string}
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external navigate: (navigation, [#Profile], routeParams) => unit = "navigate"
type link = {enabledStatus: string}

type group = {
  name: Nullable.t<string>,
  joinLink: Nullable.t<link>,
  memberCount: float,
  lockStatus: string,
}

@get external groupDetails: Util.convoWithDetails => group = "details"
@get external members: Util.convoWithDetails => Nullable.t<array<Profile.view>> = "members"

@module("#/alf") @scope("atoms") external mtLg: Style.t = "mt_lg"
@module("#/alf") @scope("atoms") external mtXs: Style.t = "mt_xs"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope("atoms") external pxLg: Style.t = "px_lg"
@module("#/alf") @scope("atoms") external text2xl: Style.t = "text_2xl"
@module("#/alf") @scope("atoms") external fontBold: Style.t = "font_bold"
@module("#/alf") @scope("atoms") external mb4xl: Style.t = "mb_4xl"

module UserAvatar = {
  type props = {@as("type") kind: [#labeler | #user], size: float, avatar: Nullable.t<string>}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module Labels = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCard") external make: React.component<props> = "Labels"
}

module Button = {
  type props = {
    color: [#secondary],
    size: [#small],
    label: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module InviteLinkDialog = {
  type props = {
    convo: Util.convoWithDetails,
    owner: Profile.view,
    moderationOpts: Profile.options,
    isOwner: bool,
    control: BadgeUi.dialogControl,
  }

  @module("./InviteLinkDialog") external make: React.component<props> = "InviteLinkDialog"
}

type addOptions = {onSuccess: unit => unit, onError: unknown => unit}
type addParams = {members: array<string>, profiles: array<Profile.view>}
type addMutation = {mutate: addParams => unit}

@module("#/state/queries/messages/add-group-members")
external useAddGroupMembers: (string, addOptions) => addMutation = "useAddGroupMembers"

@get external rawOpen: BadgeUi.dialogControl => unit => unit = "open"

module DialogOuter = {
  type nativeOptions = {fullHeight: bool}

  type props = {
    control: BadgeUi.dialogControl,
    testID: string,
    nativeOptions: nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module AddMembersFlow = {
  type props = {
    convo: Util.convoWithDetails,
    title: string,
    onAddMembers: (array<string>, array<Profile.view>) => unit,
  }

  @module("#/components/dms/AddMembersFlow")
  external make: React.component<props> = "AddMembersFlow"
}
