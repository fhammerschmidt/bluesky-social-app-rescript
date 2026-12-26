type haptics
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@send external tap: haptics => unknown = "tap"
@send external longPress: haptics => unknown = "longPress"

@module("#/lib/hooks/useHideBottomBarBorder")
external useHideBottomBarBorderForScreen: unit => unit = "useHideBottomBarBorderForScreen"

@module("#/alf") external iosCallback: (unit => unit) => Nullable.t<unit => unit> = "ios"

module PressableScale = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    onPress: unit => unit,
    onLongPress: Nullable.t<unit => unit>,
    onHoverIn: unit => unit,
    onHoverOut: unit => unit,
    onPressIn: unit => unit,
    onPressOut: unit => unit,
    targetScale: Nullable.t<float>,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("#/lib/custom-animations/PressableScale")
  external make: React.component<props> = "PressableScale"
}

module Avatar = {
  type props = {size: float, avatar: Nullable.t<string>, @as("type") kind: [#labeler | #user]}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

type profileQueryOptions = {did: option<string>}
type profileQuery

@module("#/state/queries/profile")
external useProfileQuery: profileQueryOptions => profileQuery = "useProfileQuery"

@get external profileData: profileQuery => Nullable.t<ProfileModeration.view> = "data"
