type loggedOutView = {requestedAccountSwitchTo?: string}

@module("#/state/shell/logged-out")
external useLoggedOutView: unit => loggedOutView = "useLoggedOutView"

module Header = {
  module Outer = {
    type props = AuthLayoutHeader.outerProps
    let make = AuthLayoutHeader.\"Outer"
  }

  module BackButton = {
    type props = {}

    @module("#/screens/Login/components/AuthLayout/AuthLayoutHeader")
    external make: React.component<props> = "BackButton"
  }

  module Content = {
    type props = AuthLayoutHeader.contentProps
    let make = AuthLayoutHeader.\"Content"
  }

  module Slot = {
    type props = AuthLayoutHeader.slotProps
    let make = AuthLayoutHeader.\"Slot"
  }
}

@module("#/components/Toast") external toast: string => unit = "show"
@module("#/logger") @scope("logger") external warn: (string, {message: string}) => unit = "warn"
