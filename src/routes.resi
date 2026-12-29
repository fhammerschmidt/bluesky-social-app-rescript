type router = {
  matchName: string => option<RouteMatcher.route>,
  matchPath: string => (string, RouteMatcher.params),
}

let router: router
