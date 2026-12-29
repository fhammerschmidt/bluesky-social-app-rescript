type params = dict<string>
type matchResult = {params: params}

type route = {
  @as("match") match_: string => option<matchResult>,
  build: 'a. option<dict<'a>> => string,
}

@unboxed type pattern = Single(string) | Many(array<string>)

let createRoute = pattern => {
  let pathParamNames = Set.make()
  let matcherPattern = pattern->String.replaceRegExpBy1Unsafe(/:([\w]+)/g, (
    ~match as _,
    ~group1,
    ~offset as _,
    ~input as _,
  ) => {
    pathParamNames->Set.add(group1)
    `(?<${group1}>[^/]+)`
  })
  let matcher = RegExp.fromString(`^${matcherPattern}([?]|$)`, ~flags="i")
  {
    match_: path => {
      let url = Url.makeWithBase(path, "http://throwaway.com")
      let params = Url.searchParams(url)->Url.entries->JsObject.fromIterableEntries
      switch matcher->RegExp.exec(Url.pathname(url)) {
      | None => None
      | Some(result) =>
        let groups = JsRegExp.groups(result)->Option.getOr(dict{})
        Some({params: JsObject.assignOne(params, groups)})
      }
    },
    build: params => {
      let params = params->Option.getOr(dict{})
      let path = pattern->String.replaceRegExpBy1Unsafe(/:([\w]+)/g, (
        ~match as _,
        ~group1,
        ~offset as _,
        ~input as _,
      ) => {
        let value = params->Dict.getUnsafe(encodeURIComponent(group1))
        let serialized = JsValue.toString(value)
        JsValue.isTruthy(value) ? serialized : "undefined"
      })
      let query = Url.emptyParams()
      NativeControl.forInKeys(params, name => {
        if !(pathParamNames->Set.has(name)) {
          Url.set(query, name, JsValue.toString(params->Dict.getUnsafe(name)))
        }
      })
      let query = Url.paramsToString(query)
      query === "" ? path : path ++ "?" ++ query
    },
  }
}

type t = array<(string, route)>

let make = description => {
  let routes = []
  for entry of Array.asIterable(JsObject.entries(description)) {
    let (screen, pattern) = entry
    switch pattern {
    | Single(pattern) => routes->Array.push((screen, createRoute(pattern)))->ignore
    | Many(patterns) =>
      for pattern of Array.asIterable(patterns) {
        routes->Array.push((screen, createRoute(pattern)))->ignore
      }
    }
  }
  routes
}

let matchName = (routes, name) => {
  let found = ref(None)
  for entry of Array.asIterable(routes) {
    let (screen, route) = entry
    if screen === name {
      found := Some(route)
      break
    }
  }
  found.contents
}

let matchPath = (routes, path) => {
  let resolved = ref(("NotFound", dict{}))
  for entry of Array.asIterable(routes) {
    let (screen, route) = entry
    switch route.match_(path) {
    | None => ()
    | Some({params}) =>
      resolved := (screen, params)
      break
    }
  }
  resolved.contents
}
