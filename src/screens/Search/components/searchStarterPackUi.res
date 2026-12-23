module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Profile = Bindings.ProfileModeration

type linkOptions = {to: string, displayText: string, onPress: unit => unit}
type linkAction = {onPress: Ui.gestureEvent => unit}
@module("#/components/Link") external useLink: linkOptions => linkAction = "useLink"

module Link = {
  type props = {
    to: string,
    label: string,
    onHoverIn: unit => unit,
    onPress: unit => unit,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module OpenButton = {
  type props = {
    label: string,
    onHoverIn: unit => unit,
    onPress: Ui.gestureEvent => unit,
    variant: [#solid],
    color: [#secondary],
    size: [#small],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Avatar = {
  type props = {
    size: float,
    avatar: Nullable.t<string>,
    @as("type") kind: [#labeler | #user],
    moderation: Profile.ui,
    style: Style.t,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module MediaInsetBorder = {
  type props = {style: Style.t}

  @module("#/components/MediaInsetBorder")
  external make: React.component<props> = "MediaInsetBorder"
}

@module("#/alf") @scope("atoms") external z50: Style.t = "z_50"

@get external textContrastLowColor: Ui.themeAtoms => Ui.colorAtom = "text_contrast_low"
