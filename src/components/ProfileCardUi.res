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

module UserAvatar = {
  type props = {
    @as("type") kind: [#labeler | #user],
    size: float,
    avatar: Nullable.t<string>,
    moderation?: Profile.ui,
    noBorder?: bool,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module WithFollowButton = {
  type props = {profile: Profile.view, noBorder: bool, position?: int, contextProfileDid?: string}

  @module("#/view/com/profile/ProfileCard")
  external make: React.component<props> = "ProfileCardWithFollowBtn"
}

module Default = {
  type props = {
    profile: Profile.view,
    moderationOpts: Profile.options,
    logContext: [#ProfileCard | #StarterPackProfilesList],
    position: option<float>,
    contextProfileDid: option<string>,
    onPress: option<RescriptUi.gestureEvent => unit>,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "Default"
}

module Outer = {
  type props = {children: React.element}
  @module("#/components/ProfileCard") external make: React.component<props> = "Outer"
}

module Link = {
  type props = {profile: Profile.view, children: React.element}
  @module("#/components/ProfileCard") external make: React.component<props> = "Link"
}

module Header = {
  type props = {children: React.element}
  @module("#/components/ProfileCard") external make: React.component<props> = "Header"
}

module Avatar = {
  type props = {profile: Profile.view, moderationOpts: Profile.options, size?: float}
  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module NameAndHandle = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCard") external make: React.component<props> = "NameAndHandle"
}

module Labels = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCard") external make: React.component<props> = "Labels"
}

module Description = {
  type props = {profile: Profile.view}
  @module("#/components/ProfileCard") external make: React.component<props> = "Description"
}

module Handle = {
  type props = {profile: Profile.view, textStyle?: Bindings.NativeStyle.t}
  @module("#/components/ProfileCard") external make: React.component<props> = "Handle"
}

@module("#/state/queries/useCurrentAccountProfile")
external useCurrentAccountProfile: unit => option<Profile.view> = "useCurrentAccountProfile"
