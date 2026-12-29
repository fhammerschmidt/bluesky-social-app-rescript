module Profile = ProfileModeration
module Style = NativeStyle
module Ui = RescriptUi

type account = {did: string}
@get external accountStatus: account => option<string> = "status"
type session = {currentAccount?: account, hasSession: bool}
@get @return(nullable) external currentAccount: session => option<account> = "currentAccount"
@module("#/state/session") external useSession: unit => session = "useSession"

let useIsSelf = profile => {
  let {?currentAccount} = useSession()
  currentAccount->Option.map(account => account.did == Profile.did(profile))->Option.getOr(false)
}

type dialogControl = DialogTypes.control
@module("#/components/Dialog") external useDialogControl: unit => dialogControl = "useDialogControl"
@module("#/components/Dialog") external useDialogContext: unit => dialogControl = "useDialogContext"
@send external openDialog: dialogControl => unit = "open"
@send external close: dialogControl => unit = "close"
@send external closeThen: (dialogControl, unit => unit) => unit = "close"
@send external preventDefault: Ui.gestureEvent => unit = "preventDefault"

module DialogOuter = {
  type nativeOptions = {preventExpansion: bool}

  type props = {
    control: dialogControl,
    nativeOptions?: nativeOptions,
    testID?: string,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module DialogScrollableInner = {
  type props = {
    label: string,
    style: Style.t,
    contentContainerStyle?: Style.t,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module DialogButton = {
  type props = {
    testID?: string,
    label: string,
    onPress: unit => unit,
    color: [#primary | #secondary],
    size: [#large],
    variant?: [#ghost],
    onAccessibilityEscape?: unit => unit,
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
    disabled?: bool,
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

module DialogAlignedOuter = {
  type webOptions = {alignCenter: bool}

  type props = {
    control: dialogControl,
    webOptions: webOptions,
    nativeOptions: DialogOuter.nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module RoundCloseButton = {
  type props = {
    label: string,
    size: [#small],
    shape: [#round],
    color: [#secondary],
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module CheckboxPill = {
  type props = {
    role: [#checkbox],
    @as("aria-checked") checked: bool,
    label: string,
    size: [#small],
    color: [#secondary_inverted | #secondary],
    style: option<Style.t>,
    onPress: unit => unit,
    testID: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module SizedButtonIcon = {
  type props = {icon: TEMPLATE.icon, size?: [#xs]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module StyledButtonText = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module SaveButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    disabled: bool,
    size: [#large],
    color: [#primary],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@get external openAction: dialogControl => Ui.gestureEvent => unit = "open"

module SmallStyledButton = {
  type props = {
    label: string,
    color: [#secondary],
    size: [#small],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

// Small buttons with the existing optional shape/hit target and disabled props.
module SmallActionButton = {
  type props<'result> = {
    testID?: string,
    size: [#small],
    color: [#secondary | #primary],
    label: string,
    onPress: unit => 'result,
    shape?: [#round],
    hitSlop?: Ui.hitSlop,
    disabled?: bool,
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'result>> = "Button"
}

@get external openCallback: dialogControl => unit => unit = "open"
@get external closeCallback: dialogControl => unit => unit = "close"

@get external accounts: session => array<account> = "accounts"

module Handle = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module Close = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Close"
}
