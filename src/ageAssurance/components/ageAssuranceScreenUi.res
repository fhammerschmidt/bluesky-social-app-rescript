module Style = NativeStyle

type logoutReason = [#AgeAssuranceNoAccessScreen | #AgeAssuranceDataUnavailableScreen]
type sessionApi = {logoutCurrentAccount: logoutReason => unit}
@module("#/state/session") external useSessionApi: unit => sessionApi = "useSessionApi"

@module("#/state/birthdate")
external useIsBirthdateUpdateAllowed: unit => bool = "useIsBirthdateUpdateAllowed"

type otherRequiredDataQuery = {isFetching: bool, refetch: unit => unknown}

@module("#/ageAssurance/data")
external useOtherRequiredDataQuery: unit => otherRequiredDataQuery = "useOtherRequiredDataQuery"

module BirthdateButton = {
  type props = {
    color: [#primary],
    size: [#large],
    label: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Logo = {
  type props = {width: float, textFill: string}
  @module("#/components/icons/Logo") external make: React.component<props> = "Full"
}

type emptyProps = {}

module BottomSheetOutlet = {
  @module("@bsky.app/bottom-sheet") external make: React.component<emptyProps> = "BottomSheetOutlet"
}

module PortalOutlet = {
  @module("#/components/Portal") external make: React.component<emptyProps> = "Outlet"
}

module LoadError = {
  type secondaryAction = {label: string, onPress: unit => unit}

  type props = {
    icon: TEMPLATE.icon,
    title: string,
    message: string,
    onRetry: unit => unit,
    isRetrying: bool,
    secondaryAction: secondaryAction,
  }

  @module("#/components/Error") external make: React.component<props> = "Error"
}

type shownMetric = {
  accountCreatedAt: string,
  isAARegion: bool,
  hasDeclaredAge: bool,
  canUpdateBirthday: bool,
}

@send external metricShown: (PostUi.analytics, string, shownMetric) => unknown = "metric"
