let getTabNavigationAction: (TabToNavItem.sidebarTab, option<string>) => ReactNavigation.action
let getTabResetAction: (TabToNavItem.sidebarTab, option<string>) => ReactNavigation.action

let getHomeNavigationAction: (
  option<ReactNavigation.state>,
  option<NavigationActionTypes.mode>,
) => ReactNavigation.action

let getMessagesNavigationAction: (
  option<NavigationActionTypes.messagesParams>,
  option<ReactNavigation.state>,
  option<NavigationActionTypes.mode>,
) => ReactNavigation.action

let getCommonNavigationAction: (
  NavigationActionTypes.destination<'params>,
  option<ReactNavigation.state>,
) => ReactNavigation.action
