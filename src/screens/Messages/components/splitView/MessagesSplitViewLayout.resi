type routeParams = {conversation?: string}
type route = {name: string, params: Nullable.t<routeParams>}

type props = {
  children: React.element,
  navigation: ReactNavigation.navigation,
  route: route,
}

let renderMessagesSplitViewLayout: props => React.element
