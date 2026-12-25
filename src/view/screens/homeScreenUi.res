type starterPackParams = {name: string, rkey: string}
type route

type props = {
  route: route,
  navigation: Bindings.ReactNavigation.navigation,
}

@get external route: props => route = "route"
@get external navigation: props => Bindings.ReactNavigation.navigation = "navigation"
@get external name: route => string = "name"
@get external params: route => Nullable.t<starterPackParams> = "params"
@get external packName: starterPackParams => Nullable.t<string> = "name"
@get external rkey: starterPackParams => Nullable.t<string> = "rkey"

@get
external currentAccount: BadgeUi.session => Nullable.t<BadgeUi.account> = "currentAccount"

@get
external preferencesData: ProfileListScreenUi.preferencesQuery => Nullable.t<
  ProfileListScreenUi.preferences,
> = "data"

type loggedOutControls = {setShowLoggedOut: bool => unit}

@module("#/state/shell/logged-out")
external useLoggedOutViewControls: unit => loggedOutControls = "useLoggedOutViewControls"

module HeaderModeProvider = {
  type props = {children: React.element}

  @module("#/view/com/util/MainScrollProvider")
  external make: React.component<props> = "HomeHeaderModeProvider"
}

// The original screen forwards all navigator props to the ready component.
@module("./HomeScreenReady")
external ready: React.component<dict<unknown>> = "HomeScreenReady"
