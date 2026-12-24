module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration

type page = {subscriptions: array<Profile.view>}
type subscriptions = {pages: array<page>}

type activityQuery = {
  data: Nullable.t<subscriptions>,
  isPending: bool,
  isError: bool,
  error: unknown,
  isFetchingNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
  hasNextPage: bool,
}

@module("#/state/queries/activity-subscriptions")
external useActivitySubscriptionsQuery: unit => activityQuery = "useActivitySubscriptionsQuery"

@module("#/lib/strings/errors") external cleanError: unknown => string = "cleanError"
type errorDetails = {message: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, errorDetails) => unit = "error"

@module("#/state/cache/profile-shadow")
external useProfileShadow: Profile.view => Profile.view = "useProfileShadow"

module List = {
  type item = {item: Profile.view}

  // Native/web List receives the original React Native capitalized component keys.
  type rawProps = {
    @as("ListHeaderComponent") listHeaderComponent: React.element,
    data: array<Profile.view>,
    keyExtractor: Profile.view => string,
    renderItem: item => React.element,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    @as("ListEmptyComponent") listEmptyComponent: option<React.element>,
    @as("ListFooterComponent") listFooterComponent: React.element,
    windowSize: float,
  }

  @module("#/view/com/util/List") external make: React.component<rawProps> = "List"
}

module CardAvatar = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module CardNameAndHandle = {
  type props = {profile: Profile.view, moderationOpts: Profile.options, inline: bool}
  @module("#/components/ProfileCard") external make: React.component<props> = "NameAndHandle"
}

module EditButton = {
  type props = {
    label: string,
    size: [#small],
    color: [#primary],
    variant: [#solid],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@get external openCallback: BadgeUi.dialogControl => unit => unit = "open"

module SubscribeDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    profile: Profile.view,
    moderationOpts: Profile.options,
    includeProfile: bool,
  }

  @module("#/components/activity-notifications/SubscribeProfileDialog")
  external make: React.component<props> = "SubscribeProfileDialog"
}

module PrivacyLink = {
  type props = {label: string, to: SettingsList.linkTarget, style: Style.t, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module Loader = {
  type props = {size: [#lg]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module TipOuter = {
  type props = {@as("type") kind: [#tip], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Outer"
}

@module("#/alf") @scope("atoms") external borderTransparent: Style.t = "border_transparent"
@module("#/alf") @scope("atoms") external ptXl: Style.t = "pt_xl"
