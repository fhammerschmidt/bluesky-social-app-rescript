module Navigation = ReactNavigation

let rec getRootNavigation = navigation =>
  // Retain the existing navigator traversal sequence (check, then fetch).
  if Option.isSome(Navigation.getParent(navigation)) {
    getRootNavigation(Navigation.getParent(navigation)->Option.getUnsafe)
  } else {
    navigation
  }

let rootIndex = state =>
  switch Navigation.stateIndex(state) {
  | Some(index) if JsValue.isTruthy(index) => index
  | _ => 0
  }

let rec descend = node =>
  switch Navigation.routeState(node) {
  | Some(state) =>
    switch Navigation.stateRoutesOptional(state) {
    | Some(routes) =>
      let index = Navigation.stateIndex(state)->Option.getOr(Array.length(routes) - 1)
      descend(Array.getUnsafe(routes, index))
    | None => node
    }
  | None => node
  }

let getCurrentRoute = state =>
  switch state {
  | None => Navigation.routeFromDefault({name: "Home", params: None})
  | Some(state) => descend(Array.getUnsafe(Navigation.stateRoutes(state), rootIndex(state)))
  }

let isTab = (current, route) =>
  current === route || current === route ++ "Tab" || current === route ++ "Inner"

let isSecondaryRoot = (activeTab, current) =>
  switch (activeTab, current) {
  | ("AtmosphereTab", "Atmosphere")
  | ("FeedsTab", "Feeds")
  | ("ListsTab", "Lists")
  | ("BookmarksTab", "Bookmarks")
  | ("SettingsTab", "Settings") => true
  | _ => false
  }

let isStateAtTabRoot = state =>
  switch state {
  | None => true
  | Some(stateValue) =>
    let current = getCurrentRoute(state)->Navigation.routeName
    let activeTab =
      Navigation.stateRoutes(stateValue)
      ->Array.getUnsafe(rootIndex(stateValue))
      ->Navigation.routeName
    isTab(current, "Home") ||
    isTab(current, "Search") ||
    isSecondaryRoot(activeTab, current) ||
    isTab(current, "Messages") ||
    isTab(current, "Notifications") ||
    isTab(current, "MyProfile")
  }

type profileRoute = {routeName: string, profileName?: string, currentHandle?: string}

let isCurrentProfileRoute = ({routeName, ?profileName, ?currentHandle}: profileRoute) =>
  routeName === "MyProfile" ||
    (routeName === "Profile" &&
      currentHandle->Option.mapOr(false, value => value !== "" && profileName === Some(value)))

type tabState = | @as(0) InsideAtRoot | @as(1) Inside | @as(2) Outside

let \"TabState" = {
  "0": "InsideAtRoot",
  "1": "Inside",
  "2": "Outside",
  "InsideAtRoot": InsideAtRoot,
  "Inside": Inside,
  "Outside": Outside,
}

let secondaryTabRoutes = dict{
  "Atmosphere": "AtmosphereTab",
  "Feeds": "FeedsTab",
  "Lists": "ListsTab",
  "Bookmarks": "BookmarksTab",
  "Settings": "SettingsTab",
}

let getTabState = (state, tab) =>
  switch state {
  | None => Outside
  | Some(stateValue) =>
    let current = getCurrentRoute(state)->Navigation.routeName
    let activeTab =
      Navigation.stateRoutes(stateValue)
      ->Array.getUnsafe(rootIndex(stateValue))
      ->Navigation.routeName
    switch secondaryTabRoutes->Dict.get(tab) {
    | Some(secondary) if JsValue.isTruthy(secondary) =>
      if activeTab !== secondary {
        Outside
      } else {
        current === tab ? InsideAtRoot : Inside
      }
    | _ =>
      if isTab(current, tab) {
        InsideAtRoot
      } else if isTab(activeTab, tab) {
        Inside
      } else {
        Outside
      }
    }
  }

let buildStateObject = (stack, route, params, existing) => {
  let row: Navigation.existingRoute = {name: route, params}
  if stack === "Flat" {
    Navigation.stateFromFlat({index: 0, routes: [row]})
  } else {
    let routes = Array.fromIterable(Array.asIterable(existing->Option.getOr([])))
    routes->Array.push(row)->ignore
    Navigation.stateFromNested({
      index: 0,
      routes: [{name: stack, state: {index: Array.length(routes) - 1, routes}}],
    })
  }
}

type tabFlags = {
  isAtHome: bool,
  isAtSearch: bool,
  isAtAtmosphere: bool,
  isAtFeeds: bool,
  isAtLists: bool,
  isAtBookmarks: bool,
  isAtSettings: bool,
  isAtNotifications: bool,
  isAtMyProfile: bool,
  isAtMessages: bool,
}

// A Profile route exposes this parameter only after its name is checked.
type profileParams = {name: string}
@get external profileParams: Navigation.stateRoute => profileParams = "params"
