@get external hasDeclaredAge: ModerationScreenUi.flags => bool = "hasDeclaredAge"
@get external isLoading: ModerationScreenUi.ageState => bool = "isLoading"

module Button = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    style: NativeStyle.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Dot = {
  type props = {inline: bool}
  @module("#/features/nuxs/components/Dot") external make: React.component<props> = "Dot"
}

module PromptOuter = {
  type props = {control: BadgeUi.dialogControl, testID: string, children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "Outer"
}

type click = {onPress: NativeEvents.gestureResponderEvent => Nullable.t<bool>}

@module("#/components/Link")
external createStaticClickIfUnmodified: (unit => unit) => click = "createStaticClickIfUnmodified"

module InlineLinkText = {
  type route = {screen: string}

  type props = {
    to: route,
    label: string,
    style: NativeStyle.t,
    onPress: NativeEvents.gestureResponderEvent => Nullable.t<bool>,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

@get external ageFlags: ModerationScreenUi.ageAssurance => ModerationScreenUi.flags = "flags"
@get external ageState: ModerationScreenUi.ageAssurance => ModerationScreenUi.ageState = "state"
@send external closeResult: BadgeUi.dialogControl => unknown = "close"

module CloseButton = {
  type props = {
    label: string,
    size: [#large],
    color: [#primary],
    onPress: unit => unknown,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
