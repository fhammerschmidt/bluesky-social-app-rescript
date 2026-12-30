type event = {source: [#app], time: float, event: string, payload: unknown, metadata: unknown}
type batch = {events: array<event>}

type t = {
  mutable maxBatchSize: int,
  start: unit => unit,
  track: 'payload 'metadata. (MetricEvent.event<'payload>, 'payload, option<'metadata>) => unit,
  flush: unit => unit,
}

@module("#/env") external metricsApiHost: string = "METRICS_API_HOST"
let trackingEndpoint = metricsApiHost ++ "/t"
let logger = Logger.create(Some(#metric), Some(dict{}))
let minBackoffMs = 30000.0
let maxBackoffMs = 5.0 * 60.0 * 1000.0

let trim = (queue, maxBatchSize) => {
  if Array.length(queue) > maxBatchSize {
    JsArray.spliceRemoveAt(queue, 0.0, Int.toFloat(Array.length(queue) - maxBatchSize))->ignore
  }
}

let takeAll = queue => JsArray.spliceRemoveAt(queue, 0.0, Int.toFloat(Array.length(queue)))

let make = () => {
  let started = ref(false)
  let queue = []
  let failedQueue = []
  let backoffMs = ref(0.0)
  let backoffUntil = ref(0.0)
  let resetBackoff = () => {
    backoffMs.contents = 0.0
    backoffUntil.contents = 0.0
  }
  let sendBatch = async (events, isRetry, getMaxBatchSize) => {
    let recover = (reason: JsPromise.reason) => {
      if NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
        backoffMs.contents = Math.min(
          backoffMs.contents === 0.0 ? minBackoffMs : backoffMs.contents * 2.0,
          maxBackoffMs,
        )
        backoffUntil.contents = Date.now() + backoffMs.contents
        if !isRetry {
          JsArray.pushSpread(failedQueue, events)->ignore
          trim(failedQueue, getMaxBatchSize())
        }
      } else {
        logger.error(
          LoggerTypes.Text("Failed to send metrics"),
          Some(dict{"safeMessage": JsValue.methodToStringNullable(JsValue.toUnknown(reason))}),
        )
      }
    }
    // Beacon is synchronous; do not manufacture a Promise turn before clearing backoff.
    let pending = NativeControl.tryCatchSync(
      () => {
        let body = JsObject.stringify(JsValue.toUnknown({events: events}))
        let beacon = if AppEnv.isWeb {
          BrowserSharing.navigatorIfPresent->Option.filter(nav =>
            JsValue.isTruthy(BrowserSharing.sendBeaconValue(nav))
          )
        } else {
          None
        }
        switch beacon {
        | Some(nav) =>
          let succeeded = BrowserSharing.sendBeacon(
            nav,
            trackingEndpoint,
            BrowserMedia.blobFromString([body], {mime: "application/json"}),
          )
          if !succeeded {
            JsExn.throw(JsError.make("Failed to fetch: sendBeacon returned false"))
          }
          resetBackoff()
          None
        | None =>
          Some(
            Fetch.postKeepalive(
              trackingEndpoint,
              {
                method: #POST,
                headers: dict{"Content-Type": "application/json"},
                body: JsObject.stringify(JsValue.toUnknown({events: events})),
                keepalive: true,
              },
            ),
          )
        }
      },
      reason => {
        recover(reason)
        None
      },
    )
    switch pending {
    | None => ()
    | Some(pending) =>
      let finish = NativeControl.createConditionalAwaitChainGuard(
        _ => true,
        pending => pending,
        (_, response) => {
          if Fetch.ok(response) {
            resetBackoff()
            None
          } else {
            Some({
              pending: Fetch.text(response)->JsPromise.catchMap(_ => "Unknown error"),
              finish: error =>
                JsExn.throw(
                  JsError.make(
                    `${JsValue.toString(Fetch.status(response))} Failed to fetch — ${error}`,
                  ),
                ),
            })
          }
        },
        () => (),
        recover,
      )
      await finish(pending)
    }
  }
  let rec client: t = {
    maxBatchSize: 100,
    start: () => {
      if !started.contents {
        started.contents = true
        Timer.setInterval(() => client.flush(), 10000.0)->ignore
        AppState.onAppStateChange(state => {
          if state === #active {
            if Array.length(failedQueue) > 0 {
              sendBatch(takeAll(failedQueue), true, () => client.maxBatchSize)->ignore
            }
          } else {
            // Later listeners may enqueue final duration events in this same transition.
            Timer.queueMicrotask(() => client.flush())
          }
        })->ignore
      }
    },
    track: (event, payload, metadata) => {
      client.start()
      let event = {
        source: #app,
        time: Date.now(),
        event: (event :> string),
        payload: JsValue.toUnknown(payload),
        metadata: switch metadata {
        | Some(metadata) => JsValue.toUnknown(metadata)
        | None => JsValue.toUnknown(dict{})
        },
      }
      Array.push(queue, event)->ignore
      logger.debug(`event: ${event.event}`, Some(event))
      if Array.length(queue) > client.maxBatchSize {
        client.flush()
      }
    },
    flush: () => {
      if Array.length(queue) > 0 {
        if Date.now() < backoffUntil.contents {
          trim(queue, client.maxBatchSize)
        } else {
          sendBatch(takeAll(queue), false, () => client.maxBatchSize)->ignore
        }
      }
    },
  }
  client
}

// All real construction sites use this constructor/factory and do not depend on prototype identity.
let \"MetricsClient" = make
