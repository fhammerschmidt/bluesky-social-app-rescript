module Navigation = ReactNavigation

let nativeLinkActionConfig: Navigation.linkingActionOptions = {
  screens: dict{"HomeTab": {initialRouteName: "Home"}},
}

let getPathFromState = state => {
  let node = NavigationRoutes.getCurrentRoute(state)
  switch Routes.router.matchName(Navigation.routeName(node)) {
  | None => "/"
  | Some(route) => route.build(Some(Navigation.routeParams(node)->Option.getOr(dict{})))
  }
}

let getStateFromPath = rawPath => {
  let path = TrendingWidgetLinks.stripWidgetTopicParams(rawPath)
  let (name, params) = Routes.router.matchPath(path)
  let build = (stack, route) => NavigationRoutes.buildStateObject(stack, route, params, None)
  if String.includes(path, "intent/") {
    AppEnv.isNative ? None : Some(build("Flat", "Home"))
  } else {
    let normalizedPath = String.startsWith(path, "/") ? path : "/" ++ path
    let normalizedPath = String.split(normalizedPath, "?")->Array.getUnsafe(0)
    if RegExp.test(UrlHelpers.chatInviteCodeRegex, normalizedPath) {
      Some(build(AppEnv.isNative ? "HomeTab" : "Flat", "Home"))
    } else if AppEnv.isNative {
      switch name {
      | "Search"
      | "Notifications"
      | "Home"
      | "Messages"
      | "Atmosphere"
      | "Feeds"
      | "Lists"
      | "Bookmarks"
      | "Settings" =>
        Some(build(name ++ "Tab", name))
      | _ =>
        Some(
          NavigationRoutes.buildStateObject(
            "HomeTab",
            name,
            params,
            Some([{name: "Home", params: dict{}}]),
          ),
        )
      }
    } else {
      Some(build("Flat", name))
    }
  }
}

let getActionFromState = (state, options) =>
  Navigation.getActionFromState(state, AppEnv.isNative ? Some(nativeLinkActionConfig) : options)

let \"LINKING" = {
  "prefixes": ["bsky://", "bluesky://", "https://bsky.app"],
  "getPathFromState": getPathFromState,
  "getStateFromPath": getStateFromPath,
  "getActionFromState": getActionFromState,
}

let getNavigationActionFromPath = path =>
  getStateFromPath(path)->Option.flatMap(state => getActionFromState(state, None))
