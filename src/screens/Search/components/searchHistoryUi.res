module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Profile = Bindings.ProfileModeration
module Prompt = DraftUi.Prompt.Basic

module BlockDrawerGesture = {
  type props = {children: React.element}

  @module("#/view/shell/BlockDrawerGesture")
  external make: React.component<props> = "BlockDrawerGesture"
}

module ClearAllButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    size: [#tiny],
    color: [#secondary],
    style: Style.t,
    testID: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RenderButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RemoveButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    hitSlop?: Ui.hitSlop,
    size: [#small | #tiny],
    variant: [#ghost | #outline],
    color: [#secondary],
    shape: [#round],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ProfileLink = {
  type props = {
    to: string,
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Avatar = {
  type props = {
    avatar: Nullable.t<string>,
    @as("type") kind: [#labeler | #user],
    size: float,
    moderation: Profile.ui,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

@module("#/lib/constants") external createHitslop: float => Ui.hitSlop = "createHitslop"
@module("#/alf") @scope("atoms") external flexNowrap: Style.t = "flex_nowrap"
@module("#/alf") @scope("atoms") external pr5xl: Style.t = "pr_5xl"
@module("#/alf") @scope("atoms") external py2xs: Style.t = "py_2xs"
@module("#/alf") @scope("atoms") external bgTransparent: Style.t = "bg_transparent"
