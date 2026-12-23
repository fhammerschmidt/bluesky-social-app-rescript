module Style = Bindings.NativeStyle
module Feed = RescriptAtproto.FeedView
module Ui = RescriptUi

type size = [#"2xs" | #xs | #sm | #md | #lg | #xl | #"2xl" | #"3xl" | #"4xl"]
@module("#/components/icons/common") external sizes: dict<float> = "sizes"
@get_index external iconSize: (dict<float>, size) => float = ""

@module("#/lib/routes/links")
external makeCustomFeedLink: (string, string) => string = "makeCustomFeedLink"

@module("#/alf") @scope("atoms") external pt2xl: Style.t = "pt_2xl"
@module("#/alf") @scope("atoms") external pXs: Style.t = "p_xs"
@module("#/alf") @scope("atoms") external textLg: Style.t = "text_lg"

module FeedLink = {
  type props = {
    to: string,
    label: string,
    style: Style.t,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Avatar = {
  type props = {@as("type") kind: [#algo], size: float, avatar: Nullable.t<string>}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

type textProps = dict<unknown>
@get external textStyle: textProps => Style.t = "style"
@module("#/components/Typography") external rawText: React.component<textProps> = "Text"

type pressable = Bindings.NativeControls.pressableComponent

@module("#/lib/custom-animations/PressableScale")
external pressableScale: pressable = "PressableScale"

@module("#/alf") external nativePressable: pressable => option<pressable> = "native"

module Button = {
  type props = {
    label: string,
    size: [#small],
    variant: [#ghost],
    color: [#secondary],
    shape: [#round],
    @as("PressableComponent") pressableComponent: option<pressable>,
    onPress: Nullable.t<unit => unit>,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size: [#lg | #md]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module SaveButton = {
  type props = {
    pin: bool,
    view: Feed.t,
    size: [#large],
    color: [#secondary],
    variant: [#ghost],
    shape: [#square],
    text: bool,
  }

  @module("#/components/FeedCard") external make: React.component<props> = "SaveButton"
}
