let getRootNavigation: ReactNavigation.navigation => ReactNavigation.navigation
let getCurrentRoute: option<ReactNavigation.state> => ReactNavigation.stateRoute
let isTab: (string, string) => bool
let isStateAtTabRoot: option<ReactNavigation.state> => bool
type profileRoute = {routeName: string, profileName?: string, currentHandle?: string}
let isCurrentProfileRoute: profileRoute => bool
type tabState = | @as(0) InsideAtRoot | @as(1) Inside | @as(2) Outside

let \"TabState": {
  "0": string,
  "1": string,
  "2": string,
  "InsideAtRoot": tabState,
  "Inside": tabState,
  "Outside": tabState,
}

let getTabState: (option<ReactNavigation.state>, string) => tabState

let buildStateObject: (
  string,
  string,
  dict<string>,
  option<array<ReactNavigation.existingRoute>>,
) => ReactNavigation.state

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

type profileParams = {name: string}
@get external profileParams: ReactNavigation.stateRoute => profileParams = "params"
