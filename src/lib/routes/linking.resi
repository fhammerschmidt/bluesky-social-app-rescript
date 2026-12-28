let \"LINKING": {
  "prefixes": array<string>,
  "getPathFromState": option<ReactNavigation.state> => string,
  "getStateFromPath": string => option<ReactNavigation.state>,
  "getActionFromState": (
    ReactNavigation.state,
    option<ReactNavigation.linkingActionOptions>,
  ) => option<ReactNavigation.action>,
}

let getNavigationActionFromPath: string => option<ReactNavigation.action>
