module Profile = Bindings.ProfileModeration

@module("#/state/queries/profile")
external useProfileBlockMutationQueue: Profile.view => (
  unit => promise<unknown>,
  unit => promise<unknown>,
) = "useProfileBlockMutationQueue"

@module("#/env") external isIos: bool = "IS_IOS"

@module("#/screens/Profile/components/GermButton")
external isGermButtonShown: (Nullable.t<Profile.germ>, Profile.view, option<string>) => bool =
  "isGermButtonShown"

module GermButton = {
  type props = {profile: Profile.view, germ: Profile.germ}

  @module("#/screens/Profile/components/GermButton")
  external make: React.component<props> = "GermButton"
}

@module("#/components/KnownFollowers")
external shouldShowKnownFollowers: Nullable.t<Profile.knownFollowers> => Nullable.t<bool> =
  "shouldShowKnownFollowers"

module KnownFollowers = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/KnownFollowers") external make: React.component<props> = "KnownFollowers"
}

module DebugFieldDisplay = {
  type props = {subject: Profile.view}

  @module("#/components/DebugFieldDisplay")
  external make: React.component<props> = "DebugFieldDisplay"
}

module Description = {
  type props = {
    testID: string,
    style: Bindings.NativeStyle.t,
    numberOfLines: int,
    selectable?: bool,
    value: Bindings.RichText.t,
    enableTags: bool,
    authorHandle: string,
    shouldProxyLinks: bool,
  }

  @module("#/components/RichText") external make: React.component<props> = "RichText"
}

@module("#/env") external isNative: bool = "IS_NATIVE"

type session = {hasSession: bool, currentAccount?: BadgeUi.account}
@module("#/state/session") external useSession: unit => session = "useSession"

type haptics = {tap: unit => unit, confirm: unit => unit}
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"

@module("#/state/session")
external useRequireAuth: unit => (unit => promise<unit>) => unit = "useRequireAuth"

@module("#/state/queries/profile")
external useProfileFollowMutationQueue: (
  Profile.view,
  [#ProfileHeader],
) => (unit => promise<unknown>, unit => promise<unknown>) = "useProfileFollowMutationQueue"

module EditProfileDialog = {
  type props = {profile: Profile.view, control: BadgeUi.dialogControl}

  @module("#/screens/Profile/Header/EditProfileDialog")
  external make: React.component<props> = "EditProfileDialog"
}

module SubscribeProfileButton = {
  type props = {profile: Profile.view, moderationOpts: Profile.options, disableHint: option<bool>}

  @module("#/components/activity-notifications/SubscribeProfileButton")
  external make: React.component<props> = "SubscribeProfileButton"
}

module ProfileMenu = {
  type props = {profile: Profile.view}
  @module("#/view/com/profile/ProfileMenu") external make: React.component<props> = "ProfileMenu"
}

let germButton = (profile, viewerDid) => {
  let germ = switch profile->Profile.associated {
  | Some(associated) => associated->Profile.germ
  | None => Nullable.undefined
  }
  if isGermButtonShown(germ, profile, viewerDid) {
    switch germ {
    | Nullable.Value(germ) => Some(<GermButton germ profile />)
    | _ => None
    }
  } else {
    None
  }
}
