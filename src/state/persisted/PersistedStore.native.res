let defaults = PersistedSchema.defaults
let storageKey = "BSKY_STORAGE"
let state = ref(defaults)
type logDetails = {message: JsPromise.reason}
type textLog = {message: string}
@module("#/logger") @scope("logger") external logError: (string, logDetails) => unit = "error"
@module("#/logger") @scope("logger") external logText: (string, textLog) => unit = "error"
@module("#/storage") @scope("device") external removeAll: unit => unit = "removeAll"

let readRaw = NativeControl.createPreparedAwaitRecovery(
  () => (),
  () => None,
  (_, _) => (),
  () => AsyncStorage.getItem(storageKey),
  (_, raw) => raw,
  (_, reason) => {
    logError("persisted state: failed reading root state from storage", {message: reason})
    Null.null
  },
)

let init = async () => {
  let raw = await readRaw()
  switch raw {
  | Null.Value(data) if data !== "" =>
    PersistedSchema.tryParse(data)->Option.forEach(parsed =>
      state := PersistedNormalize.normalizeData(parsed)
    )
  | _ => ()
  }
}

let get = key => PersistedSchema.get(state.contents, key)
// Native is single-instance; the in-memory state is the latest view.
let readLatest = key => PersistedSchema.get(state.contents, key)

let persist = NativeControl.createAwaitGuard(
  raw => AsyncStorage.setItem(storageKey, raw),
  () => (),
  reason => logError("persisted state: failed writing root state to storage", {message: reason}),
)

let writeToStorage = value =>
  switch PersistedSchema.tryStringify(value) {
  | Some(raw) if raw !== "" => persist(raw)
  | _ => Promise.resolve()
  }

let write = async (key, value) => {
  state :=
    PersistedNormalize.withValue(state.contents, key, value)->PersistedNormalize.normalizeData
  await writeToStorage(state.contents)
}

let onUpdate = (_key, _cb) => () => ()

let clearStorage = NativeControl.createAwaitGuard(
  () => AsyncStorage.removeItem(storageKey),
  removeAll,
  reason => logText("persisted store: failed to clear", {message: JsPromise.rawToString(reason)}),
)
