module Ui = RescriptUi
module Style = NativeStyle

// These are application-owned entry points, not duplicate third-party bindings.
type emptyProps = {}
type childrenProps = {children: React.element}

module ErrorBoundary = {
  type props = {style?: Style.t, children: React.element}
  @module("#/view/com/util/ErrorBoundary") external make: React.component<props> = "ErrorBoundary"
}

module RoutesContainer = {
  @module("#/Navigation") external make: React.component<childrenProps> = "RoutesContainer"
}

type navigatorProps = {layout: childrenProps => React.element}

module TabsNavigator = {
  @module("#/Navigation") external make: React.component<navigatorProps> = "TabsNavigator"
}

module FlatNavigator = {
  @module("#/Navigation") external make: React.component<navigatorProps> = "FlatNavigator"
}

module MutedWords = {
  @module("#/components/dialogs/MutedWords")
  external make: React.component<emptyProps> = "MutedWordsDialog"
}

module Signin = {
  @module("#/components/dialogs/Signin") external make: React.component<emptyProps> = "SigninDialog"
}

module Email = {
  @module("#/components/dialogs/EmailDialog")
  external make: React.component<emptyProps> = "EmailDialog"
}

module Nux = {
  let make = NuxDialogs.\"NuxDialogs"
}

module Report = {
  @module("#/components/moderation/ReportDialog")
  external make: React.component<emptyProps> = "GlobalReportDialog"
}

module PortalOutlet = {
  @module("#/components/Portal") external make: React.component<emptyProps> = "Outlet"
}

module PolicyPortal = {
  @module("#/components/PolicyUpdateOverlay") external make: React.component<emptyProps> = "Outlet"
}

module TakenDown = {
  @module("#/screens/TakendownNavigator")
  external make: React.component<emptyProps> = "TakendownNavigator"
}

module Deactivated = {
  @module("#/screens/Deactivated") external make: React.component<emptyProps> = "Deactivated"
}

module PassiveAnalytics = {
  @module("#/analytics/PassiveAnalytics")
  external make: React.component<emptyProps> = "PassiveAnalytics"
}

type policyContext = {state: {completed: bool}}

@module("#/components/PolicyUpdateOverlay")
external usePolicyUpdateContext: unit => policyContext = "usePolicyUpdateContext"

@module("#/state/util")
external useCloseAnyActiveElement: unit => unit => bool = "useCloseAnyActiveElement"

@module("#/lib/notifications/notifications")
external useNotificationsRegistration: unit => unit = "useNotificationsRegistration"

@module("#/lib/hooks/useNotificationHandler")
external useNotificationsHandler: unit => unit = "useNotificationsHandler"

@module("#/lib/notifications/channels")
external useNotificationChannels: unit => unit = "useNotificationChannels"

@module("#/alf/util/systemUI")
external setSystemUITheme: ([#theme], Ui.theme) => unit = "setSystemUITheme"

type welcomeModalControl = {isOpen: bool, @as("open") open_: unit => unit, close: unit => unit}

@module("#/components/hooks/useWelcomeModal")
external useWelcomeModal: unit => welcomeModalControl = "useWelcomeModal"

module WelcomeModal = {
  type props = {control: welcomeModalControl}
  @module("#/components/WelcomeModal") external make: React.component<props> = "WelcomeModal"
}

// A taken-down/deactivated account excludes the normal shell and redirect.
type phase = Unavailable | NoAccess | Ready

let phase = (state: AgeAssuranceTypes.state) =>
  if state.error === Some(#"account-data") {
    Unavailable
  } else if state.access === #none {
    NoAccess
  } else {
    Ready
  }

let accountStatus = (account: option<SessionAccount.t>) =>
  account->Option.flatMap(account => account.status)

let overlayColor = (theme: Ui.theme, ~android) =>
  switch ShellComposerUi.themeName(theme) {
  | #light => "rgba(0, 57, 117, 0.1)"
  | #dark => android ? "rgba(16, 133, 254, 0.1)" : "rgba(1, 82, 168, 0.1)"
  | #dim => "rgba(10, 13, 16, 0.8)"
  }
