type navigation = {goBack: unit => unit}

@module("#/screens/Login/components/AuthLayout/context")
external navigationContext: React.Context.t<Null.t<navigation>> = "AuthLayoutNavigationContext"

module Navigation = {
  let make = React.Context.provider(navigationContext)
}

type loggedOutView = {requestedAccountSwitchTo?: string}

@module("#/state/shell/logged-out")
external useLoggedOutView: unit => loggedOutView = "useLoggedOutView"

module Header = {
  module Outer = {
    type props = {children: React.element}

    @module("#/screens/Login/components/AuthLayout") @scope("Header")
    external make: React.component<props> = "Outer"
  }

  type emptyProps = {}

  module BackButton = {
    @module("#/screens/Login/components/AuthLayout") @scope("Header")
    external make: React.component<emptyProps> = "BackButton"
  }

  module Content = {
    @module("#/screens/Login/components/AuthLayout") @scope("Header")
    external make: React.component<emptyProps> = "Content"
  }

  module Slot = {
    @module("#/screens/Login/components/AuthLayout") @scope("Header")
    external make: React.component<emptyProps> = "Slot"
  }
}

@module("#/components/Toast") external toast: string => unit = "show"
@module("#/logger") @scope("logger") external warn: (string, {message: string}) => unit = "warn"
