module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration

type params = {convoId: string, did: string}
type screen = [#list | #conversation]
type shadow

@module("#/state/cache/profile-shadow")
external useProfileShadow: Profile.view => shadow = "useProfileShadow"

@module("#/state/queries/profile")
external useBlockMutationQueue: shadow => (unit => promise<unknown>, unit => promise<unknown>) =
  "useProfileBlockMutationQueue"

type queryOptions = {did: string}
type query = {data: Nullable.t<Profile.view>, isPending: bool, isError: bool}

@module("#/state/queries/profile")
external useProfileQuery: queryOptions => query = "useProfileQuery"

type navigation
type state
type action
type actionParams = {animation: [#pop]}
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external getState: navigation => state = "getState"
@send external dispatch: (navigation, action) => unit = "dispatch"

@module("#/lib/routes/navigation")
external navigationAction: (actionParams, state, [#replace]) => action =
  "getMessagesNavigationAction"

type mutationOptions = {onMutate: unit => unit, onError: unit => unit}
type mutation = {mutate: unit => unit}

@module("#/state/queries/messages/leave-conversation")
external useLeaveConvo: (string, mutationOptions) => mutation = "useLeaveConvo"

@module("#/components/Dialog")
external useDialogContext: unit => BadgeUi.dialogControl = "useDialogContext"

@send external closeWithCallback: (BadgeUi.dialogControl, unit => unit) => unit = "close"
type breakpoints = {gtMobile: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"
type buttonSize = [#small | #large]
type platformSize = {native: buttonSize, web: buttonSize}
@module("#/alf") external platformSize: platformSize => buttonSize = "platform"

@module("react")
external useActions: array<string> => (array<string>, array<string> => unit) = "useState"

@module("#/alf") @scope("atoms") external py5xl: Style.t = "py_5xl"
@module("#/alf") @scope("atoms") external gap2xl: Style.t = "gap_2xl"

module Outer = {
  type nativeOptions = {preventExpansion: bool}

  type props = {
    control: BadgeUi.dialogControl,
    onClose?: unit => unit,
    nativeOptions: nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module Handle = {
  @module("#/components/Dialog") external make: React.component<dict<unknown>> = "Handle"
}

module Close = {
  @module("#/components/Dialog") external make: React.component<dict<unknown>> = "Close"
}

module ScrollableInner = {
  type props = {label: string, style: Style.t, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Loader = {
  type props = {size: [#lg]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module Button = {
  type props = {
    label: string,
    onPress: unit => unit,
    size: buttonSize,
    color: [#secondary | #negative | #primary],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Group = {
  type props = {
    label: string,
    values: array<string>,
    onChange: array<string> => unit,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

module Item = {
  type props = {name: string, label: string, disabled?: bool, children: React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module Checkbox = {
  @module("#/components/forms/Toggle") external make: React.component<dict<unknown>> = "Checkbox"
}

module LabelText = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "LabelText"
}
