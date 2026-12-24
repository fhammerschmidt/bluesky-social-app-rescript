module Style = Bindings.NativeStyle

type context = [#Onboarding | #Standalone]
type flowState = OnboardingContactsUi.flowState
type flowAction = OnboardingContactsUi.flowAction

type flowProps = {
  state: flowState,
  dispatch: flowAction => unit,
  onBack?: unit => unit,
  onCancel: unit => unit,
  context?: context,
}

@module("#/components/contacts/state")
external goBackContext: React.Context.t<option<unit => unit>> = "FindContactsGoBackContext"

module SkipScreen = {
  type props = {
    state: flowState,
    dispatch: flowAction => unit,
    context: context,
    onSkip: unit => unit,
  }
}

module PhoneInput = {
  @module("#/components/contacts/screens/PhoneInput")
  external make: React.component<SkipScreen.props> = "PhoneInput"
}

module VerifyNumber = {
  @module("#/components/contacts/screens/VerifyNumber")
  external make: React.component<SkipScreen.props> = "VerifyNumber"
}

module GetContacts = {
  type props = {
    state: flowState,
    dispatch: flowAction => unit,
    context: context,
    onCancel: unit => unit,
  }

  @module("#/components/contacts/screens/GetContacts")
  external make: React.component<props> = "GetContacts"
}

module ViewMatches = {
  type props = {
    state: flowState,
    dispatch: flowAction => unit,
    context: context,
    onNext: unit => unit,
  }

  @module("#/components/contacts/screens/ViewMatches")
  external make: React.component<props> = "ViewMatches"
}

type nux = {completed: bool}
type nuxResult = {nux: option<nux>}

@module("#/state/queries/nuxs") @scope("Nux")
external bannerNux: string = "FindContactsDismissibleBanner"

@module("#/state/queries/nuxs") external useNux: string => nuxResult = "useNux"
type nuxUpdate = {id: string, completed: bool, data: option<unknown>}
type nuxMutation = {mutate: nuxUpdate => unit, variables: unknown}
@module("#/state/queries/nuxs") external useSaveNux: unit => nuxMutation = "useSaveNux"
@module("#/env") external isWeb: bool = "IS_WEB"

module FlowLink = {
  type route = {screen: [#FindContactsFlow]}

  type props = {
    to: route,
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module DismissButton = {
  type props = {
    label: string,
    hitSlop: Bindings.NativeEvents.hitSlop,
    onPress: unit => unit,
    style: Style.t,
    hoverStyle: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module InfoButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    hitSlop: Bindings.NativeEvents.hitSlop,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module DoneButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    size: [#large],
    color: [#primary],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ScrollableInner = {
  type props = {label: string, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

@get external openCallback: BadgeUi.dialogControl => unit => unit = "open"

@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isNative: bool = "IS_NATIVE"

@module("#/state/shell")
external useEnableMinimalShellMode: unit => unit = "useEnableMinimalShellMode"

module ErrorScreen = {
  type props = {title: string, message: string, showHeader: bool}
  @module("#/view/com/util/error/ErrorScreen") external make: React.component<props> = "ErrorScreen"
}
