// Bump persistedVersion when a persisted cache format becomes incompatible.
type options = {persistedVersion?: float}
type structured<'args> = (string, 'args, options)

let createQueryKey = (root, args, options: option<options>): structured<'args> => (
  root,
  args,
  options->Option.getOr({}),
)

@get_index external at: (unknown, int) => unknown = ""
@get external length: unknown => int = "length"

let isQueryPersisted = key => {
  let key = JsValue.toUnknown(key)
  JsObject.isArray(key) &&
  length(key) === 3 &&
  typeof(at(key, 0)) === #string && {
    let args = at(key, 1)
    let options = at(key, 2)
    typeof(args) === #object &&
    JsValue.isTruthy(args) &&
    typeof(options) === #object &&
    JsValue.isTruthy(options) &&
    JsObject.hasProperty(options, "persistedVersion") &&
    typeof(JsObject.get(options, "persistedVersion")) === #number
  }
}

type data<'page, 'param> = {pageParams: array<'param>, pages: array<'page>}

let truncate = JsPromise.assimilatedAsync(async ((client, key: ReactQuery.queryKey)) => {
  client
  ->ReactQuery.setQueriesData({queryKey: key}, (old: Nullable.t<data<unknown, unknown>>) =>
    switch old {
    | Nullable.Value(data) if JsValue.isTruthy(data) =>
      Nullable.make({
        pageParams: data.pageParams->Array.slice(~start=0, ~end=1),
        pages: data.pages->Array.slice(~start=0, ~end=1),
      })
    | _ => old
    }
  )
  ->ignore
  client->ReactQuery.invalidateQueries({queryKey: key})
})

let truncateAndInvalidate = (client, key) => truncate((client, key))

external asQueryKey: structured<'args> => ReactQuery.queryKey = "%identity"
