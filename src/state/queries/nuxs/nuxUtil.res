type raw = dict<unknown>

type appNux = {
  id: string,
  completed: bool,
  expiresAt?: string,
  data: option<dict<unknown>>,
}

@get external rawId: raw => string = "id"
@get external rawData: raw => Nullable.t<string> = "data"
@get external appId: appNux => string = "id"
@get external appData: appNux => option<dict<unknown>> = "data"
external validated: dict<unknown> => appNux = "%identity"
@module("#/env") external isWeb: bool = "IS_WEB"

let omitData = source =>
  if isWeb {
    JsObject.omitOwnEnumerable(source, ["data"])
  } else {
    JsObject.omitBabelRest(source, ["data"])
  }

let withData = (rest, data) =>
  if isWeb {
    let result = dict{}
    JsObject.copyOwnEnumerableTo(result, rest)
    JsObject.defineProperty(
      result,
      JsObject.String("data"),
      {value: data, enumerable: true, configurable: true, writable: true},
    )->ignore
    result
  } else {
    JsObject.copyWithOverrides(rest, dict{"data": data})
  }

let parseAppNux = nux => {
  if !(Definitions.nuxNames->Set.has(rawId(nux))) {
    None
  } else if !ZodSchema.safeParse(BskyPreferences.nuxSchema, nux).success {
    None
  } else {
    let data = rawData(nux)
    let rest = omitData(nux)
    let schema = Definitions.schema(Definitions.\"NuxSchemas", rawId(nux))
    if JsValue.isTruthy(schema) && JsValue.isTruthy(data) {
      let parsed = JsObject.parseUnknown(Nullable.getUnsafe(data))
      let schema = Nullable.getUnsafe(schema)
      if !ZodSchema.safeParse(schema, parsed).success {
        None
      } else {
        Some(validated(withData(rest, parsed)))
      }
    } else {
      Some(validated(withData(rest, JsValue.toUnknown(Nullable.undefined))))
    }
  }
}

let serializeAppNux = nux => {
  let data = appData(nux)
  let rest = omitData(nux)
  let schema = Definitions.schema(Definitions.\"NuxSchemas", appId(nux))
  let result = withData(rest, JsValue.toUnknown(Nullable.undefined))
  if JsValue.isTruthy(schema) {
    ZodSchema.parse(Nullable.getUnsafe(schema), data)->ignore
    Dict.set(result, "data", JsValue.toUnknown(JsObject.stringify(JsValue.toUnknown(data))))
  }
  ZodSchema.parse(BskyPreferences.nuxSchema, result)->ignore
  result
}

// Cache the parsed array by its raw input, including absent values.
@inline(never)
let parseNuxs = rawNuxs =>
  switch rawNuxs {
  | Nullable.Value(nuxs) =>
    switch Nullable.make(JsArray.map(nuxs, parseAppNux)) {
    | Nullable.Value(mapped) =>
      Nullable.make(JsArray.filterPresent(mapped, JsArray.booleanPredicate))
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }
