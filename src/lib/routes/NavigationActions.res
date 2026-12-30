module Navigation = ReactNavigation

let tabName = (tab: TabToNavItem.sidebarTab) => (tab :> string) ++ "Tab"

/** Select a tab without replacing its existing child stack. */
let getTabNavigationAction = (tab, _profileName) => Navigation.commonNavigateName(tabName(tab))

let getTabResetAction = (tab, _profileName) =>
  Navigation.commonReset({"index": 0, "routes": [{"name": tabName(tab)}]})

let ownsRoute = (state, name) =>
  state
  ->Option.flatMap(Navigation.routeNames)
  ->Option.mapOr(false, names => names->Array.includes(name))

/** Prefer the local Home screen when the current stack owns it. */
let getHomeNavigationAction = (state, mode) =>
  if ownsRoute(state, "Home") {
    switch mode {
    | Some(#replace) => Navigation.stackReplaceName("Home")
    | _ => Navigation.commonNavigateName("Home")
    }
  } else {
    Navigation.commonNavigate("HomeTab", {"screen": "Home"})
  }

/** Conversations can be opened in any native stack, including outside MessagesTab. */
let getMessagesNavigationAction = (params, state, mode) =>
  if ownsRoute(state, "Messages") {
    switch mode {
    | Some(#replace) => Navigation.stackReplace("Messages", params)
    | _ => Navigation.commonNavigate("Messages", params)
    }
  } else {
    Navigation.commonNavigate("MessagesTab", {"screen": "Messages", "params": params})
  }

/** Keep external common destinations in the active tab, with Home as the startup fallback. */
let getCommonNavigationAction = (destination: CommonRoute.t, state) => {
  let tab =
    state
    ->Option.flatMap(state =>
      Navigation.stateIndex(state)
      ->Option.flatMap(index => Navigation.stateRoutes(state)->Array.get(index))
      ->Option.map(Navigation.routeName)
    )
    ->Option.getOr("HomeTab")
  Navigation.commonNavigate(
    tab,
    {
      "screen": CommonRoute.Runtime.name(destination),
      "params": CommonRoute.Runtime.params(destination),
    },
  )
}
