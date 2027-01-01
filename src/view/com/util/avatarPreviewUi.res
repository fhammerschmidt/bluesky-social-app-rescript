module Profile = ProfileModeration
module Style = NativeStyle

// Original preview props are an open object: read excluded fields once, then
// preserve all enumerable rest keys, including symbols, for the avatar.
@get external moderation: dict<unknown> => Nullable.t<Profile.ui> = "moderation"
@get external profile: dict<unknown> => Profile.view = "profile"
@get external disableHoverCard: dict<unknown> => Nullable.t<bool> = "disableHoverCard"
@get external disableNavigation: dict<unknown> => Nullable.t<bool> = "disableNavigation"
@get external disableLink: dict<unknown> => Nullable.t<bool> = "disableLink"
@get external onBeforePress: dict<unknown> => Nullable.t<unit => unknown> = "onBeforePress"
@get external live: dict<unknown> => Nullable.t<bool> = "live"
@get external kind: dict<unknown> => Nullable.t<AvatarReadOnly.kind> = "type"
@get external size: dict<unknown> => float = "size"
@module("./AvatarReadOnly") external rawAvatar: React.component<dict<unknown>> = "UserAvatar"
@module("#/env") external isWebTouchDevice: bool = "IS_WEB_TOUCH_DEVICE"

@module("#/state/queries/unstableProfileCache")
external unstableCacheProfileView: (ReactQuery.client, Profile.view) => unknown =
  "unstableCacheProfileView"

type profileLink = {did: string, handle: string}
@module("#/lib/routes/links") external makeProfileLink: profileLink => string = "makeProfileLink"

module ProfileHoverCard = {
  type props = {did: string, disable: Nullable.t<bool>, children: React.element}

  @module("#/components/ProfileHoverCard")
  external make: React.component<props> = "ProfileHoverCard"
}

module Button = {
  type props = {
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Link = {
  type props = {
    label: string,
    accessibilityHint: string,
    to: string,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

// The memoized preview forwards open avatar props internally. Closed callers
// can use this shared typed subset without reconstructing the foreign object.
module Previewable = {
  type props = {
    size: float,
    profile: ProfileModeration.view,
    moderation?: ProfileModeration.ui,
    @as("type") kind?: AvatarReadOnly.kind,
  }

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}
