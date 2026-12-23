module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module Ui = RescriptUi

type account = {did: string}
type session = {currentAccount?: account}
@module("#/state/session") external useSession: unit => session = "useSession"

let useIsSelf = profile => {
  let {?currentAccount} = useSession()
  currentAccount->Option.map(account => account.did == Profile.did(profile))->Option.getOr(false)
}

type dialogControl
@module("#/components/Dialog") external useDialogControl: unit => dialogControl = "useDialogControl"
@send external openDialog: dialogControl => unit = "open"
@send external close: dialogControl => unit = "close"
@send external closeThen: (dialogControl, unit => unit) => unit = "close"
@send external preventDefault: Ui.gestureEvent => unit = "preventDefault"

module DialogOuter = {
  type nativeOptions = {preventExpansion: bool}
  type props = {control: dialogControl, nativeOptions: nativeOptions, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module DialogScrollableInner = {
  type props = {label: string, style: Style.t, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module DialogButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    color: [#primary | #secondary],
    size: [#large],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module RenderBadgeButton = {
  type props = {
    label: string,
    hitSlop: Ui.hitSlop,
    onPress: Ui.gestureEvent => unit,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

// A native React setter accepts both a direct boolean and a functional update.
// This union erases without a wrapper, including when forwarded to Tooltip.
@unboxed
type boolUpdate = Value(bool) | Update(bool => bool)

@module("react") external useBoolState: bool => (bool, boolUpdate => unit) = "useState"
