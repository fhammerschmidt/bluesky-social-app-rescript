module Navigation = ReactNavigation

let getTabNavigationAction = (tab: TabToNavItem.sidebarTab, profileName) =>
  switch tab {
  | #MyProfile => Navigation.commonNavigate("Profile", {"name": profileName->Option.getOr("me")})
  | tab => Navigation.commonNavigateName(tab :> string)
  }

let getTabResetAction = (tab: TabToNavItem.sidebarTab, profileName) =>
  switch tab {
  | #MyProfile =>
    Navigation.commonReset({
      "index": 0,
      "routes": [{"name": "Profile", "params": {"name": profileName->Option.getOr("me")}}],
    })
  | tab => Navigation.commonReset({"index": 0, "routes": [{"name": (tab :> string)}]})
  }

let getHomeNavigationAction = (_state, mode) =>
  switch mode {
  | Some(#replace) => Navigation.stackReplaceName("Home")
  | _ => Navigation.commonNavigateName("Home")
  }

let getMessagesNavigationAction = (
  params: option<NavigationActionTypes.messagesParams>,
  _state,
  mode,
) => {
  // Native transition hints should not become query parameters in web URLs.
  // Keep the remaining own enumerable fields just as the original JS rest.
  let params =
    params->Option.mapOr(dict{}, params => JsObject.omitOwnEnumerable(params, ["animation"]))
  switch mode {
  | Some(#replace) => Navigation.stackReplace("Messages", Some(params))
  | _ => Navigation.commonNavigate("Messages", params)
  }
}

let getCommonNavigationAction = (destination: NavigationActionTypes.destination<'params>, _state) =>
  Navigation.commonNavigateDestination(destination)
