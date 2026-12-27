module Profile = ProfileModeration

module NamePlaceholder = {
  type props = ProfileCardMain.NamePlaceholderView.props
  let make = ProfileCardMain.\"NamePlaceholder"
}

module Name = {
  type props = ProfileCardMain.NameView.props
  let make = ProfileCardMain.\"Name"
}

@module("#/state/cache/profileShadow")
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
  type props = ProfileCardMain.DefaultView.props
  let make = ProfileCardMain.\"Default"
}

module Outer = {
  type props = ProfileCardMain.OuterView.props
  let make = ProfileCardMain.\"Outer"
}

module Link = {
  type props = {profile: Profile.view, children: React.element}
  @module("#/components/ProfileCardMain") external make: React.component<props> = "Link"
}

module Header = {
  type props = ProfileCardMain.HeaderView.props
  let make = ProfileCardMain.\"Header"
}

module Avatar = {
  type props = ProfileCardMain.AvatarView.props
  let make = ProfileCardMain.\"Avatar"
}

module NameAndHandle = {
  type props = ProfileCardMain.NameAndHandleView.props
  let make = ProfileCardMain.\"NameAndHandle"
}

module Labels = {
  type props = ProfileCardMain.LabelsView.props
  let make = ProfileCardMain.\"Labels"
}

module Description = {
  type props = ProfileCardMain.DescriptionView.props
  let make = ProfileCardMain.\"Description"
}

module Handle = {
  type props = ProfileCardMain.HandleView.props
  let make = ProfileCardMain.\"Handle"
}

@module("#/state/queries/useCurrentAccountProfile")
external useCurrentAccountProfile: unit => option<Profile.view> = "useCurrentAccountProfile"

module FollowButton = {
  type props = ProfileCardMain.followProps
  let make = ProfileCardMain.\"FollowButton"
}

// The public Link really supports render-function children as well as nodes.
module RenderLink = {
  type props = {
    profile: Profile.view,
    style: NativeStyle.t,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/ProfileCardMain") external make: React.component<props> = "Link"
}
