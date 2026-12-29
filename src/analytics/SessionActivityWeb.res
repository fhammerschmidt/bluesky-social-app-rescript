type source = [BrowserNavigation.activityEventType | #mount | #return]
type sessionRecord = {id: string, lastEventAt?: float}
type activityRecord = {id: string, lastEventAt: float}

type activityLog = {
  source: source,
  action: [#created | #rotated | #retained],
  elapsedMs: option<float>,
}

@module("#/analytics/identifiers/session")
external readSessionRecord: unit => option<sessionRecord> = "readSessionRecord"

@module("#/storage") @scope("device")
external setRecord: (array<string>, activityRecord) => unit = "set"

@module("#/env") external isDev: bool = "IS_DEV"
let ttl = 30.0 * 60.0 * 1000.0
let activityInterval = 5000.0

// Check expiry before recording activity; publish a fresh record, not a mutation of the cached validation result.
let recordSessionActivity = (source: source) => {
  let current = readSessionRecord()
  let now = Date.now()
  let elapsedMs =
    current->Option.flatMap(record => record.lastEventAt)->Option.map(last => now - last)
  let expired = elapsedMs->Option.mapOr(false, elapsed => elapsed >= ttl)
  let id = switch current {
  | Some(record) if !expired => record.id
  | _ => JsValue.toString(NativeUuid.v4())
  }
  let record = {id, lastEventAt: now}
  setRecord(["analyticsSession"], record)
  if isDev && (current->Option.isNone || expired || source === #mount || source === #return) {
    let action = switch current {
    | None => #created
    | Some(_) if expired => #rotated
    | Some(_) => #retained
    }
    JsValue.consoleDebug(
      `${id->String.slice(~start=-8)} analytics session`,
      {source, action, elapsedMs},
    )
  }
}

// Capture before React root/document listeners, including non-bubbling nested scrolls.
let observeSessionActivity = () => {
  let lastRecordedAt = ref(Float.Constants.negativeInfinity)
  let isEngaged = () =>
    BrowserNavigation.visibilityState === #visible && BrowserNavigation.documentHasFocus()
  let recordActivity = source => {
    let now = Date.now()
    if !(now >= lastRecordedAt.contents && now - lastRecordedAt.contents < activityInterval) {
      recordSessionActivity(source)
      lastRecordedAt.contents = now
    }
  }
  let onReturn = _ =>
    if isEngaged() {
      recordActivity(#return)
    }
  let onFocus = event => {
    if (
      BrowserNavigation.activityTarget(event) === JsValue.toUnknown(BrowserNavigation.globalWindow)
    ) {
      onReturn(event)
    }
  }
  let onActivity = event => {
    if BrowserNavigation.isTrustedActivity(event) && isEngaged() {
      recordActivity(BrowserNavigation.activityType(event) :> source)
    }
  }
  let listeners: array<(
    BrowserNavigation.activityListenerType,
    BrowserNavigation.activityEvent => unit,
  )> = [
    (#keydown, onActivity),
    (#pointerdown, onActivity),
    (#click, onActivity),
    // Run before editor handling, with input as a fallback if beforeinput is absent.
    (#beforeinput, onActivity),
    (#input, onActivity),
    (#scroll, onActivity),
    (#popstate, onActivity),
    (#focus, onFocus),
    (#visibilitychange, onReturn),
    (#pageshow, onReturn),
  ]
  for entry of Array.asIterable(listeners) {
    let (name, listener) = entry
    BrowserNavigation.globalWindow->BrowserNavigation.addActivityListener(
      name,
      listener,
      {capture: true, passive: true},
    )
  }
  if isEngaged() {
    recordActivity(#mount)
  }
  () => {
    for entry of Array.asIterable(listeners) {
      let (name, listener) = entry
      BrowserNavigation.globalWindow->BrowserNavigation.removeActivityListener(name, listener, true)
    }
  }
}

let useSessionActivity = () => React.useLayoutEffect0(() => Some(observeSessionActivity()))
