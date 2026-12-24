module Profile = Bindings.ProfileModeration

module NamePlaceholder = {
  @module("#/components/ProfileCard")
  external make: React.component<dict<unknown>> = "NamePlaceholder"
}

module Name = {
  type props = {
    profile: Profile.view,
    moderationOpts: Profile.options,
    style?: Bindings.NativeStyle.t,
    textStyle?: Bindings.NativeStyle.t,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "Name"
}

@module("#/state/cache/profile-shadow")
external useProfileShadow: Profile.view => Profile.view = "useProfileShadow"
