// The SDK objects are open: copy all enumerable data before overwriting known typed fields.
external copiedPayload: dict<unknown> => GrowthBook.payload = "%identity"
external copiedOptions: dict<unknown> => GrowthBook.options = "%identity"
external copiedRefreshOptions: dict<unknown> => GrowthBook.refreshOptions = "%identity"

let completePayload = payload => {
  let fields = dict{}
  JsObject.copyOwnEnumerableTo(fields, payload)
  Dict.set(
    fields,
    "savedGroups",
    JsValue.toUnknown(GrowthBook.savedGroups(payload)->Nullable.toOption->Option.getOr(dict{})),
  )
  Dict.set(
    fields,
    "experiments",
    JsValue.toUnknown(GrowthBook.experiments(payload)->Nullable.toOption->Option.getOr([])),
  )
  copiedPayload(fields)
}

let optionsWithGroups = (
  options: GrowthBook.options,
  groups: Nullable.t<GrowthBook.savedGroups>,
) => {
  let fields = dict{}
  JsObject.copyOwnEnumerableTo(fields, options)
  Dict.set(fields, "savedGroups", JsValue.toUnknown(groups))
  copiedOptions(fields)
}

let bypassCache = (options: GrowthBook.refreshOptions) => {
  let fields = dict{}
  JsObject.copyOwnEnumerableTo(fields, options)
  Dict.set(fields, "skipCache", JsValue.toUnknown(true))
  copiedRefreshOptions(fields)
}

let logger = FeatureLogger.create(FeatureLogger.context)
let lastLoggedPayload: WeakMap.t<GrowthBook.client, string> = WeakMap.make()
type source = [#"html-fallback" | #sdk]

type payloadLog = {
  source: source,
  dateUpdated: Nullable.t<string>,
  featureCount: int,
  savedGroupCount: int,
}

let logPayload = (client, source: source) => {
  let payload = GrowthBook.getDecryptedPayload(client)
  let dateUpdated = GrowthBook.dateUpdated(payload)
  let logKey = `${(source :> string)}:${JsValue.toString(dateUpdated)}`
  if lastLoggedPayload->WeakMap.get(client) !== Some(logKey) {
    lastLoggedPayload->WeakMap.set(client, logKey)->ignore
    let message = switch source {
    | #"html-fallback" => "GrowthBook HTML fallback applied"
    | #sdk => "GrowthBook SDK configuration applied"
    }
    FeatureLogger.info(
      logger,
      message,
      {
        source,
        dateUpdated,
        featureCount: GrowthBook.getFeatures(client)->Dict.keysToArray->Array.length,
        savedGroupCount: GrowthBook.savedGroups(payload)
        ->Nullable.toOption
        ->Option.getOr(dict{})
        ->Dict.keysToArray
        ->Array.length,
      },
    )
  }
}

let createGrowthBook = (options, fallback) =>
  switch fallback {
  | None => GrowthBook.make(options)
  | Some(fallback) =>
    let payload = completePayload(fallback)
    // initSync in the pinned SDK does not copy saved groups to its evaluation context.
    let client = GrowthBook.make(optionsWithGroups(options, GrowthBook.savedGroups(payload)))
    GrowthBook.initSync(client, {payload: payload})->ignore
    logPayload(client, #"html-fallback")
    client
  }

let refreshGrowthBook = async (client, options: option<GrowthBook.refreshOptions>) => {
  let previous = GrowthBook.getPayload(client)
  await GrowthBook.refreshFeatures(client, bypassCache(options->Option.getOr({})))
  let current = GrowthBook.getPayload(client)
  let currentRevision = JsDate.parse(
    GrowthBook.dateUpdated(current)->Nullable.toOption->Option.getOr(""),
  )
  if (
    !JsValue.isFiniteNumber(currentRevision) ||
    currentRevision <
    JsDate.parse(GrowthBook.dateUpdated(previous)->Nullable.toOption->Option.getOr(""))
  ) {
    await GrowthBook.setPayload(client, previous)
  } else if current !== previous {
    if (
      !JsValue.isTruthy(GrowthBook.savedGroups(current)) ||
      !JsValue.isTruthy(GrowthBook.experiments(current))
    ) {
      await GrowthBook.setPayload(client, completePayload(current))
    }
    logPayload(client, #sdk)
  }
}
