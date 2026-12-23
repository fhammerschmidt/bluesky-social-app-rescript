module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
type splitView = {isWithinSplitView: bool}

@module("#/screens/Messages/components/splitView/context")
external useSplitView: unit => splitView = "useIsWithinSplitView"

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => Nullable.t<Profile.options> = "useModerationOpts"

@module("#/state/cache/profile-shadow")
external useProfileShadow: Profile.view => Profile.view = "useProfileShadow"

@module("#/lib/routes/links") external makeProfileLink: Profile.view => string = "makeProfileLink"
@get external alerts: Profile.ui => array<BlockedByListDialog.cause> = "alerts"
@get external blurred: Profile.ui => bool = "blur"
@get external blocked: Profile.decision => bool = "blocked"

@send
external displayNameModeration: (Profile.decision, [#displayName]) => DisplayNames.moderation = "ui"

@get external pronouns: Profile.view => Nullable.t<string> = "pronouns"
type viewer = {blocking: Nullable.t<string>, blockedBy: bool}
@get external viewer: Profile.view => Nullable.t<viewer> = "viewer"
@module("#/env") external glass: bool = "IS_LIQUID_GLASS"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external flex1: Style.t = "flex_1"
@module("#/alf") @scope("atoms") external roundedXs: Style.t = "rounded_xs"
@module("#/alf") @scope("atoms") external mb2xs: Style.t = "mb_2xs"
@module("#/alf") @scope("atoms") external textLg: Style.t = "text_lg"
@get external contrast600: RescriptUi.palette => string = "contrast_600"

module Outer = {
  type props = {noBottomBorder: bool, children: React.element}
  @module("#/components/Layout") @scope("Header") external make: React.component<props> = "Outer"
}

module BackButton = {
  @module("#/components/Layout") @scope("Header")
  external make: React.component<dict<unknown>> = "BackButton"
}

module Slot = {
  type props = {children?: React.element}
  @module("#/components/Layout") @scope("Header") external make: React.component<props> = "Slot"
}

module Avatar = {
  type props = {
    size: float,
    profile: Profile.view,
    moderation: Profile.ui,
    disableHoverCard: bool,
    disableLink: bool,
  }

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

module AvatarBubbles = {
  type props = {size: float, profiles: array<Profile.view>}
  @module("#/components/AvatarBubbles") external make: React.component<props> = "AvatarBubbles"
}

type routeParams = {conversation: string}
type route = {screen: [#MessagesConversationSettings], params: routeParams}
@unboxed type target = Path(string) | Route(route)

module Link = {
  type props = {
    label: string,
    to: target,
    style: Style.t,
    accessibilityHint?: string,
    size?: [#small],
    color?: [#secondary],
    shape?: [#round],
    variant?: [#ghost],
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}
