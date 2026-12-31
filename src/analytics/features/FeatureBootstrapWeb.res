type options = GrowthBook.options
type envelope = {fetchedAt: string, payload: GrowthBook.payload}
let maxAge = 4.0 * 60.0 * 60.0 * 1000.0
let dateSchema = ZodSchema.RefinedString.make(value => JsValue.isFiniteNumber(JsDate.parse(value)))

let featureSchema =
  ZodSchema.object_(
    dict{"rules": ZodSchema.array(ZodSchema.record(ZodSchema.unknown()))->ZodSchema.optional},
  )->ZodSchema.passthrough

let payloadSchema = ZodSchema.object_(
  dict{
    "features": ZodSchema.record(featureSchema),
    "dateUpdated": dateSchema,
    "savedGroups": ZodSchema.record(
      ZodSchema.array(ZodSchema.union([ZodSchema.string(), ZodSchema.number()])),
    )->ZodSchema.optional,
  },
)->ZodSchema.passthrough

// Narrow only the successful result of the exact envelope validation.
external validatedEnvelope: unknown => envelope = "%identity"

let readFeatureBootstrap = ({apiHost, clientKey}: options) => {
  let? Some(_) = BrowserGeometry.documentIfPresent
  let? Some(element) = BrowserGeometry.getElementById("bsky-app-config")
  let? Some(text) = BrowserGeometry.textContent(element)
  if text === "" {
    None
  } else {
    try {
      let data = JsObject.parseUnknown(text)
      let schema = ZodSchema.object_(
        dict{
          "schemaVersion": ZodSchema.literal(1),
          "apiHost": ZodSchema.literal(apiHost->String.replaceRegExp(/\/+$/, "")),
          "clientKey": ZodSchema.literal(clientKey),
          "fetchedAt": dateSchema,
          "payload": payloadSchema,
        },
      )
      switch ZodSchema.safeParseDetailed(schema, data) {
      | Valid({data}) =>
        let {fetchedAt, payload} = validatedEnvelope(data)
        Date.now() - JsDate.parse(fetchedAt) > maxAge ? None : Some(payload)
      | Invalid(_) => None
      }
    } catch {
    | _ => None
    }
  }
}
