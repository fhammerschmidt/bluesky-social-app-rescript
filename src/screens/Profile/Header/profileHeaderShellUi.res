module Profile = Bindings.ProfileModeration
module Animated = Bindings.Reanimated
module Style = Bindings.NativeStyle

@module("#/lib/constants") external backHitslop: Bindings.NativeEvents.hitSlop = "BACK_HITSLOP"
type haptics = {tap: unit => unit}
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"

// State and action objects are owned by the active app navigator.
@module("#/lib/routes/navigation")
external getHomeNavigationAction: (
  Bindings.ReactNavigation.state,
  [#navigate],
) => Bindings.ReactNavigation.action = "getHomeNavigationAction"

type imageKind = [#image | #"circle-avi" | #"rect-avi"]
type dimensions = {width: float, height: float}

type image = {
  uri: string,
  thumbUri: string,
  thumbRect: Null.t<unknown>,
  thumbRef: Animated.animatedRef,
  dimensions: dimensions,
  thumbDimensions: Null.t<dimensions>,
  @as("type") kind: imageKind,
}

type lightbox = {images: array<image>, index: int}
type lightboxControls = {openLightbox: lightbox => unit}

@module("#/components/Lightbox/state")
external useLightboxControls: unit => lightboxControls = "useLightboxControls"

module BackButton = {
  type props = {
    testID: string,
    onPress: unit => unit,
    hitSlop: Bindings.NativeEvents.hitSlop,
    label: string,
    style: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module UserBanner = {
  type props = {
    @as("type") kind: [#labeler | #default],
    banner: Nullable.t<string>,
    moderation: Profile.ui,
  }

  @module("#/view/com/util/UserBanner") external make: React.component<props> = "UserBanner"
}

module UserAvatar = {
  type props = {
    @as("type") kind: [#labeler | #user],
    size: float,
    avatar: Nullable.t<string>,
    moderation: Profile.ui,
    noBorder: bool,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module LabelsOnMe = {
  type props = {labels: Nullable.t<array<Profile.label>>, style: Style.t}
  @module("#/components/moderation/LabelsOnMe") external make: React.component<props> = "LabelsOnMe"
}

module HeaderAlerts = {
  type props = {moderation: Profile.decision, profile: Profile.view, style: Style.t}

  @module("#/components/moderation/ProfileHeaderAlerts")
  external make: React.component<props> = "ProfileHeaderAlerts"
}
