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
    selectable: bool,
    value: Bindings.RichText.t,
    enableTags: bool,
    authorHandle: string,
    shouldProxyLinks: bool,
  }

  @module("#/components/RichText") external make: React.component<props> = "RichText"
}
