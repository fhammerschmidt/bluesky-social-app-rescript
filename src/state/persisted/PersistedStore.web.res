let defaults = PersistedSchema.defaults
let storageKey = "BSKY_STORAGE"
let updateEvent = "BSKY_UPDATE"
type event = {data: unknown}
type channel
@module("#/lib/broadcast") @new external createChannel: string => channel = "default"
@set external setMessageHandler: (channel, event => promise<unit>) => unit = "onmessage"
@send external postMessage: (channel, 'data) => unit = "postMessage"
@get external eventValue: unknown => JsPromise.reason = "event"
@get external wireType: JsPromise.reason => JsPromise.reason = "type"
@get external wireKey: JsPromise.reason => JsPromise.reason = "key"
type keyedUpdate = {@as("type") kind: string, key: string}
type message = {event: keyedUpdate}
type oldMessage = {event: string}
type comparison<'a> = {v: 'a}
@module("#/logger") @scope("logger") external logError: string => unit = "error"

let broadcast = createChannel("BSKY_BROADCAST_CHANNEL")
let state = ref(defaults)
let emitter = EventEmitter3.make()
let lastRawData = ref(None)
let lastResult = ref(None)

let readFromStorage = () => {
  let raw = NativeControl.tryCatchSync(
    () => BrowserStorage.getItem(BrowserStorage.localStorage, storageKey),
    _ => Null.null,
  )
  switch raw {
  | Null.Value(raw) if raw !== "" =>
    if lastRawData.contents === Some(raw) {
      lastResult.contents
    } else {
      PersistedSchema.tryParse(raw)->Option.map(result => {
        lastRawData := Some(raw)
        let normalized = PersistedNormalize.normalizeData(result)
        lastResult := Some(normalized)
        normalized
      })
    }
  | _ => None
  }
}

let onStorage = () =>
  switch readFromStorage() {
  | Some(next) if next !== state.contents =>
    state := next
    emitter->EventEmitter3.emitEmpty("update")->ignore
  | _ => ()
  }

let onBroadcastMessage = async ({data}: event) => {
  if typeof(data) === #object {
    let wire = eventValue(data)
    let shouldUpdate = switch wire {
    | JsPromise.String(name) if name === updateEvent => true
    | Null | Undefined => false
    | _ => wireType(wire) === JsPromise.String(updateEvent)
    }
    if shouldUpdate {
      switch readFromStorage() {
      | Some(next) if next === state.contents => ()
      | Some(next) =>
        state := next
        let eventName = switch wireKey(wire) {
        | JsPromise.String(key) => "update:" ++ key
        | _ => "update"
        }
        emitter->EventEmitter3.emitEmpty(eventName)->ignore
      | None =>
        logError("persisted state: handled update update from broadcast channel, but found no data")
      }
    }
  }
}

let init = async () => {
  setMessageHandler(broadcast, onBroadcastMessage)
  BrowserNavigation.setOnStorage(BrowserNavigation.globalWindow, onStorage)
  readFromStorage()->Option.forEach(next => state := next)
}

let get = key => PersistedSchema.get(state.contents, key)

// Cross-tab expiry rescue reads the newest storage without adopting the
// memoized object: the queued notification must still update listeners.
let readLatest = key =>
  switch readFromStorage() {
  | Some(next) =>
    switch PersistedSchema.getNullable(next, key) {
    | Nullable.Value(value) => value
    | Null | Undefined => get(key)
    }
  | None => get(key)
  }

let writeToStorage = value =>
  switch PersistedSchema.tryStringify(value) {
  | Some(raw) if raw !== "" =>
    NativeControl.tryCatchSync(
      () => BrowserStorage.setItem(BrowserStorage.localStorage, storageKey, Nullable.make(raw)),
      _ => (),
    )
  | _ => ()
  }

let write = async (key, value) => {
  readFromStorage()->Option.forEach(next => state := next)
  let unchanged = NativeControl.tryCatchSync(
    () =>
      JsObject.stringify(JsValue.toUnknown(({v: get(key)}: comparison<_>))) ===
        JsObject.stringify(JsValue.toUnknown(({v: value}: comparison<_>))),
    _ => false,
  )
  if !unchanged {
    state :=
      PersistedNormalize.withValue(state.contents, key, value)->PersistedNormalize.normalizeData
    writeToStorage(state.contents)
    postMessage(
      broadcast,
      ({event: {kind: updateEvent, key: PersistedSchema.Key.name(key)}}: message),
    )
    postMessage(broadcast, ({event: updateEvent}: oldMessage))
  }
}

let onUpdate = (key, cb) => {
  let listener = () => cb(get(key))
  let event = "update:" ++ PersistedSchema.Key.name(key)
  emitter->EventEmitter3.addListener("update", listener)->ignore
  emitter->EventEmitter3.addListener(event, listener)->ignore
  () => {
    emitter->EventEmitter3.removeListener("update", listener)->ignore
    emitter->EventEmitter3.removeListener(event, listener)->ignore
  }
}

let clearStorage = async () =>
  NativeControl.tryCatchSync(
    () => BrowserStorage.removeItem(BrowserStorage.localStorage, storageKey),
    _ => (),
  )
