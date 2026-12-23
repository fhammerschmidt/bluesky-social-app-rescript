module V = Bindings.JsValue

type tab = [#user | #profile | #feed | #latest]
type route = {name: string, params: Nullable.t<dict<unknown>>}
type navigation
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@module("@react-navigation/native") external useRoute: unit => route = "useRoute"
@send external replace: (navigation, string, dict<unknown>) => unit = "replace"
@send external setParams: (navigation, dict<option<string>>) => unit = "setParams"
@module("#/env") external isWeb: bool = "IS_WEB"

let getTabIndex = tab =>
  switch tab {
  | Some(#feed) => 3
  | Some(#user | #profile) => 2
  | Some(#latest) => 1
  | _ => 0
  }

let scrollToTopWeb = () =>
  if isWeb {
    Bindings.BrowserMedia.scrollTo(0., 0.)
  }

let withoutSearchParams = routeParams => {
  let parameters = SearchParams.withoutFilterParams(routeParams)
  parameters->Dict.delete("q")
  parameters->Dict.delete("tab")
  parameters
}

type props = {initialQuery: string, fixedParams: option<SearchParams.filters>}

type result = {
  query: string,
  fromMe: bool,
  filters: SearchParams.filters,
  setFilters: SearchParams.filters => unit,
  hasFilters: bool,
}

let withFixed = (filters, fixedParams) =>
  switch fixedParams {
  | Some(fixed) => dict{...filters, ...fixed}
  | None => dict{...filters}
  }

let useQueryManager = (props: props) => {
  let {initialQuery, fixedParams} = props
  let navigation = useNavigation()
  let route = useRoute()

  // Retain raw from:me in the query until advanced search promotes it.
  let query = initialQuery
  let fromMe = React.useMemo1(
    () => SearchPostsParams.extractFromMe(initialQuery).fromMe,
    [initialQuery],
  )
  let filters = React.useMemo2(() => {
    let fromRoute = SearchParams.readSearchFilters(route.params->Nullable.map(V.toUnknown))
    // Fixed profile-search params always override route values.
    withFixed(fromRoute, fixedParams)
  }, (route.params, fixedParams))

  let setFilters = React.useCallback3(next => {
    let merged = withFixed(next, fixedParams)
    if isWeb {
      // Replace the entire param set so removed filters disappear from the URL.
      let nextParams = dict{
        ...SearchParams.withoutFilterParams(route.params),
        ...SearchParams.definedFilterParams(merged)->Dict.mapValues(V.toUnknown),
      }
      navigation->replace(route.name, nextParams)
    } else {
      navigation->setParams(SearchParams.filtersToRouteParams(merged))
    }
  }, (navigation, route, fixedParams))

  React.useMemo4(() => {
    query,
    fromMe,
    filters,
    setFilters,
    hasFilters: SearchParams.hasActiveFilters(filters),
  }, (query, fromMe, filters, setFilters))
}

@send external push: (navigation, string, dict<unknown>) => unit = "push"
@send external setOpenParams: (navigation, dict<unknown>) => unit = "setParams"
type profileRoute = {name: string}
@send external navigateProfile: (navigation, [#Profile], profileRoute) => unit = "navigate"
