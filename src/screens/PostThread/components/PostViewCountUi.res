type nuxId = [#PostViewCountHint]
type nux = {completed: bool}
type nuxStatus = [#ready | #loading | #error]
type nuxResult = {nux: Nullable.t<nux>, status: nuxStatus}
type completion = {id: nuxId, completed: bool, data: option<unit>}
type saveNux = {mutate: completion => unit}

@module("#/state/queries/nuxs/nuxQueries") @scope("Nux")
external postViewCountHint: nuxId = "PostViewCountHint"

@module("#/state/queries/nuxs/nuxQueries") external useNux: nuxId => nuxResult = "useNux"
@module("#/state/queries/nuxs/nuxQueries") external useSaveNux: unit => saveNux = "useSaveNux"

@module("#/state/queries/nuxs/nuxQueries")
external saveNuxMutationKey: array<string> = "saveNuxMutationKey"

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
@get external nuxData: nuxResult => Nullable.t<nux> = "nux"
@get external nuxStatus: nuxResult => nuxStatus = "status"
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
