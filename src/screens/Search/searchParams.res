module V = Bindings.JsValue

type filterKey = [
  | #author
  | #mentions
  | #domain
  | #url
  | #tag
  | #excludeAuthor
  | #excludeMentions
  | #excludeDomain
  | #excludeUrl
  | #excludeTag
  | #lang
  | #since
  | #until
  | #replies
  | #media
  | #video
  | #following
  | #from
]

// Structured route filters are an open JS object with absent keys omitted.
type filters = dict<string>

let \"FILTER_PARAM_KEYS": array<filterKey> = [
  #author,
  #mentions,
  #domain,
  #url,
  #tag,
  #excludeAuthor,
  #excludeMentions,
  #excludeDomain,
  #excludeUrl,
  #excludeTag,
  #lang,
  #since,
  #until,
  #replies,
  #media,
  #video,
  #following,
  #from,
]

type routeValue = Bindings.JsPromise.reason

@get_index external readValue: (unknown, string) => routeValue = ""
@get_index external readFilter: (filters, filterKey) => Nullable.t<string> = ""

let readSearchFilters = routeParams => {
  let filters = Dict.make()
  switch routeParams {
  | Nullable.Value(params) if V.isTruthy(params) =>
    \"FILTER_PARAM_KEYS"->Array.forEach(key =>
      switch readValue(params, key :> string) {
      | Bindings.JsPromise.String(value) if value != "" && value != "undefined" =>
        filters->Dict.set(key :> string, value)
      | _ => ()
      }
    )
  | _ => ()
  }
  filters
}

let countActiveFilters = filters =>
  \"FILTER_PARAM_KEYS"->Array.filter(key => V.isTruthy(readFilter(filters, key)))->Array.length

let hasActiveFilters = filters => countActiveFilters(filters) > 0

type historyEntry = {q: string, filters: filters}

let serializeHistoryEntry = (q, filters) =>
  if !hasActiveFilters(filters) {
    q
  } else {
    Bindings.JsObject.stringify(V.toUnknown({q, filters}))
  }

@val @scope("JSON") external parseHistory: string => routeValue = "parse"

let parseHistoryEntry = stored =>
  try {
    switch parseHistory(stored) {
    | Bindings.JsPromise.Object(obj) =>
      switch readValue(V.toUnknown(obj), "q") {
      | Bindings.JsPromise.String(q) => {
          q,
          filters: readSearchFilters(
            Nullable.make(V.toUnknown(readValue(V.toUnknown(obj), "filters"))),
          ),
        }
      | _ => {q: stored, filters: Dict.make()}
      }
    | _ => {q: stored, filters: Dict.make()}
    }
  } catch {
  | _ => {q: stored, filters: Dict.make()}
  }

let postOnlyKeys = \"FILTER_PARAM_KEYS"->Array.filter(key => key != #lang)

let hasPostOnlyFilters = filters =>
  postOnlyKeys->Array.some(key => V.isTruthy(readFilter(filters, key)))

let truthyFilter = (filters, key) =>
  switch readFilter(filters, key) {
  | Nullable.Value(value) if V.isTruthy(value) => Some(value)
  | _ => None
  }

let filtersToRouteParams = filters => {
  let params = Dict.make()
  \"FILTER_PARAM_KEYS"->Array.forEach(key =>
    params->Dict.set(key :> string, truthyFilter(filters, key))
  )
  params
}

let definedFilterParams = filters => {
  let params = Dict.make()
  \"FILTER_PARAM_KEYS"->Array.forEach(key =>
    switch truthyFilter(filters, key) {
    | Some(value) => params->Dict.set(key :> string, value)
    | None => ()
    }
  )
  params
}

let withoutFilterParams = routeParams => {
  let base = switch routeParams {
  | Nullable.Value(route) => dict{...route}
  | _ => Dict.make()
  }
  \"FILTER_PARAM_KEYS"->Array.forEach(key => base->Dict.delete(key :> string))
  base
}

// The API object omits absent properties (not present-but-undefined).
type apiParams = dict<unknown>

type listParamKey = [
  | #authors
  | #mentions
  | #domains
  | #urls
  | #hashtags
  | #excludeAuthors
  | #excludeMentions
  | #excludeDomains
  | #excludeUrls
  | #excludeHashtags
]

type scalarParamKey = [#language | #since | #until]
type flagParamKey = [#hasMedia | #hasVideo | #following | #excludeReplies | #repliesOnly]
@get_index external readApiList: (apiParams, listParamKey) => Nullable.t<array<string>> = ""
@get_index external readApiScalar: (apiParams, scalarParamKey) => Nullable.t<string> = ""
@get_index external readApiFlag: (apiParams, flagParamKey) => Nullable.t<bool> = ""

let listValues = (filters, key) => {
  let? Some(raw) = truthyFilter(filters, key)
  let values =
    raw
    ->String.splitByRegExp(/\s+/)
    ->Array.filterMap(value =>
      switch value {
      | Some(value) if V.isTruthy(value) => Some(value)
      | _ => None
      }
    )
  values->Array.length > 0 ? Some(values) : None
}

let filterIs = (filters, key, value) =>
  switch readFilter(filters, key) {
  | Nullable.Value(raw) => raw == value
  | _ => false
  }

let listKeyMap: array<(filterKey, listParamKey)> = [
  (#author, #authors),
  (#mentions, #mentions),
  (#domain, #domains),
  (#url, #urls),
  (#tag, #hashtags),
  (#excludeAuthor, #excludeAuthors),
  (#excludeMentions, #excludeMentions),
  (#excludeDomain, #excludeDomains),
  (#excludeUrl, #excludeUrls),
  (#excludeTag, #excludeHashtags),
]

let filtersToApiParams = filters => {
  let params = Dict.make()
  listKeyMap->Array.forEach(((key, apiKey)) =>
    switch listValues(filters, key) {
    | Some(values) => params->Dict.set(apiKey :> string, V.toUnknown(values))
    | None => ()
    }
  )
  if V.isTruthy(readFilter(filters, #lang)) {
    params->Dict.set("language", V.toUnknown(readFilter(filters, #lang)))
  }
  if V.isTruthy(readFilter(filters, #since)) {
    params->Dict.set("since", V.toUnknown(readFilter(filters, #since)))
  }
  if V.isTruthy(readFilter(filters, #until)) {
    params->Dict.set("until", V.toUnknown(readFilter(filters, #until)))
  }
  if filterIs(filters, #media, "true") {
    params->Dict.set("hasMedia", V.toUnknown(true))
  }
  if filterIs(filters, #video, "true") {
    params->Dict.set("hasVideo", V.toUnknown(true))
  }
  if filterIs(filters, #following, "true") {
    params->Dict.set("following", V.toUnknown(true))
  }
  if filterIs(filters, #replies, "none") {
    params->Dict.set("excludeReplies", V.toUnknown(true))
  } else if filterIs(filters, #replies, "only") {
    params->Dict.set("repliesOnly", V.toUnknown(true))
  }
  params
}
