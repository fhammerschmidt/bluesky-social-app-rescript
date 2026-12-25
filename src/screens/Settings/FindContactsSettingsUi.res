module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Client = RescriptAtproto.Client
module Q = Bindings.ReactQuery
type dismissInput = {subject: string}

@module("#/lexicons") @scope(("app", "bsky", "contact"))
external dismissMatchMethod: Client.method<dismissInput, unit> = "dismissMatch"

@module("#/lexicons") @scope(("app", "bsky", "contact"))
external removeDataMethod: Client.method<dict<unknown>, unit> = "removeData"

@module("#/screens/Onboarding/onboardingFollow")
external bulkWriteFollows: (Client.t, Client.t, array<string>) => promise<Map.t<string, string>> =
  "bulkWriteFollows"

type shadow = {followingUri: option<string>}

@module("#/state/cache/profile-shadow")
external updateProfileShadow: (Q.client, string, shadow) => unit = "updateProfileShadow"

@module("#/components/Toast") external showToast: string => unit = "show"

@module("#/lib/constants") @scope(("urls", "website", "blog"))
external announcement: string = "findFriendsAnnouncement"

@module("#/alf") @scope(("tokens", "borderRadius")) external borderRadiusLg: float = "lg"
@module("#/alf") @scope("atoms") external py3xl: Style.t = "py_3xl"
@module("#/alf") @scope("atoms") external borderX: Style.t = "border_x"
@module("#/alf") @scope("atoms") external rounded0: Style.t = "rounded_0"

module Content = {
  type props = {contentContainerStyle: Style.t, children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Content"
}

module ErrorScreen = {
  type props = {title: string, message: string, onPressTryAgain?: unit => promise<unknown>}
  @module("#/view/com/util/error/ErrorScreen") external make: React.component<props> = "ErrorScreen"
}

module Button = {
  @unboxed type hitSlop = Pixels(float) | Insets(dict<unknown>)

  type props<'result> = {
    label: string,
    color: [#primary | #secondary | #negative_subtle | #secondary_inverted | #primary_subtle],
    size?: [#small | #large],
    variant?: [#ghost],
    style?: Style.t,
    hoverStyle?: Style.t,
    hitSlop?: hitSlop,
    onPress: unit => 'result,
    disabled?: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'result>> = "Button"
}

module Link = {
  type route = {screen: [#FindContactsFlow]}

  type props = {
    to: route,
    label: string,
    size: [#large | #small],
    color: [#primary | #primary_subtle],
    style: Style.t,
    onPress?: unit => unit,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module FollowButton = {
  type props = {
    profile: Profile.view,
    moderationOpts: Profile.options,
    logContext: [#FindContacts],
    onFollow: unit => unit,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "FollowButton"
}

module List = {
  type props = {
    data: array<Profile.view>,
    renderItem: Bindings.NativeControls.FlatList.item<Profile.view> => React.element,
    @as("ListHeaderComponent") listHeaderComponent: React.element,
    @as("ListFooterComponent") listFooterComponent: React.element,
    onRefresh: unit => unit,
    refreshing: bool,
    onEndReached: unit => unit,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

type errorToast = {@as("type") kind: [#error]}
@module("#/components/Toast") external showError: (string, errorToast) => unit = "show"
@module("#/lib/constants") external hitSlop10: dict<unknown> = "HITSLOP_10"
