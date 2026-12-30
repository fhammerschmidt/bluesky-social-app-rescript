type sessionRecord = {id: string, lastEventAt?: float}
type envelope = {data: sessionRecord}

@module("#/storage") @scope("device")
external setRecord: (array<string>, sessionRecord) => unit = "set"

@module("#/env") external isNative: bool = "IS_NATIVE"
let ttl = 5.0 * 60.0 * 1000.0

let sessionRecordSchema = ZodSchema.object_(
  dict{
    "id": ZodSchema.string()->ZodSchema.min(1.0),
    "lastEventAt": ZodSchema.number()
    ->ZodSchema.finite
    ->ZodSchema.optional
    ->ZodSchema.catchValue(None),
  },
)

let storedSessionRecordSchema = ZodSchema.object_(dict{"data": sessionRecordSchema})
// Only the successful result of the exact Zod envelope above is narrowed, keeping the validated object's actual identity/optional keys.
external validatedEnvelope: unknown => envelope = "%identity"
let cachedRaw = ref(None)
let cachedRecord = ref(None)

let isSessionIdExpired = since =>
  switch since {
  | Some(since) => Date.now() - since >= ttl
  | None => false
  }

let readSessionRecord = () => {
  let raw = AnalyticsSessionStorage.readRawSessionRecord()
  if raw === cachedRaw.contents {
    cachedRecord.contents
  } else {
    let record = switch raw {
    | Some(raw) if raw !== "" =>
      NativeControl.tryCatchSync(
        () =>
          switch ZodSchema.safeParseDetailed(
            storedSessionRecordSchema,
            JsObject.parseUnknown(raw),
          ) {
          | Valid({data}) => Some(validatedEnvelope(data).data)
          | Invalid(_) => None
          },
        reason =>
          if JsValue.isSyntaxError(reason) {
            None
          } else {
            JsExn.throw(reason)
          },
      )
    | _ => None
    }

    // Evict the previous validation result even if the new raw record is invalid or absent.
    cachedRaw.contents = raw
    cachedRecord.contents = record
    record
  }
}

let createSessionRecord = () => {
  let record = {id: JsValue.toString(NativeUuid.v4()), lastEventAt: Date.now()}
  setRecord(["analyticsSession"], record)
  record
}

let getSessionId = () =>
  switch readSessionRecord() {
  | Some(record) => record.id
  | None => createSessionRecord().id
  }

let onAppStateChanged = state => {
  switch readSessionRecord() {
  | Some(record) if state !== #active || !isSessionIdExpired(record.lastEventAt) =>
    setRecord(["analyticsSession"], {...record, lastEventAt: Date.now()})
  | _ => createSessionRecord()->ignore
  }
}

// Web activity is handled by the centrally mounted hook rather than RN Web AppState.
if isNative {
  onAppStateChanged(#active)
  AppState.onAppStateChange(onAppStateChanged)->ignore
}
