module Link = {
  type props = {
    testID: string,
    to: string,
    shouldProxy: bool,
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    onLongPress?: unit => unit,
    ref?: ReactRef.callback<unknown>,
    tabIndex?: int,
    onFocus?: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

type haptics
@module("#/lib/haptics/Haptics") external useHaptics: unit => haptics = "useHaptics"
@send external tap: haptics => unit = "tap"
@send external longPress: haptics => unit = "longPress"

module Avatar = {
  type props = {
    @as("type") kind: [#user],
    size: float,
    avatar: Nullable.t<string>,
    moderation: option<ProfileModeration.ui>,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module MenuIcon = {
  type props = {icon: React.component<dict<unknown>>, position: [#right]}
  @module("#/components/Menu") external make: React.component<props> = "ItemIcon"
}
